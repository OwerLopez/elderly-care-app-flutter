import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz;
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../main.dart';
import '../data/models/reminder.dart';
import 'base_datos_helper.dart';
import '../presentation/screens/reminder_detail_screen.dart';

/// Sistema de Notificaciones DEGRADADO pero FUNCIONAL
/// 
/// RAZÓN: Dispositivos OEM (Oppo, Xiaomi, Realme) bloquean alarmas de APKs no certificados.
/// SOLUCIÓN: Usar notificación de alta prioridad (no "alarma de sistema") con:
///   - Vibración persistente y fuerte
///   - Sonido de notificación (no de alarma)
///   - Visible en pantalla de bloqueo
///   - Botones de acción
/// 
/// LIMITACIONES CONOCIDAS EN OPPO/XIAOMI:
///   - NO despertará la pantalla si está bloqueada (requiere certificación de Play Store)
///   - El sonido puede estar limitado al volumen de "Notificaciones" (no "Alarmas")
///   - La vibración SÍ funcionará siempre
/// 
/// PARA PRODUCCIÓN: Publicar en Play Store (incluso testing interno) elimina estas restricciones.
class NotificationService {
  static final NotificationService _instance = NotificationService._();
  factory NotificationService() => _instance;
  NotificationService._();

  final FlutterLocalNotificationsPlugin _notificationsPlugin = FlutterLocalNotificationsPlugin();
  
  // CANAL ÚNICO - Para notificaciones de recordatorios
  static const String reminderChannelId = 'elderly_care_reminders';
  static const String reminderChannelName = 'Recordatorios de Medicación';
  static const String reminderChannelDesc = 'Notificaciones importantes para recordatorios de salud';

  bool _isInitialized = false;
  static const String _autoStartRequestedKey = 'auto_start_requested';

  Future<void> init() async {
    if (_isInitialized) return;

    try {
      tz.initializeTimeZones();
      try {
        tz.setLocalLocation(tz.getLocation('America/Lima'));
        debugPrint('✅ Zona horaria: America/Lima');
      } catch (e) {
        tz.setLocalLocation(tz.UTC);
        debugPrint('⚠️ Usando UTC como fallback');
      }
      
      const AndroidInitializationSettings androidSettings = 
          AndroidInitializationSettings('@mipmap/ic_launcher');
      
      const DarwinInitializationSettings iosSettings = 
          DarwinInitializationSettings(
            requestAlertPermission: true,
            requestBadgePermission: true,
            requestSoundPermission: true,
          );
      
      const InitializationSettings initSettings = InitializationSettings(
        android: androidSettings,
        iOS: iosSettings,
      );

      await _notificationsPlugin.initialize(
        initSettings,
        onDidReceiveNotificationResponse: _onNotificationTapped,
      );

      _isInitialized = true;
      debugPrint('✅ NotificationService inicializado (modo compatible OEM)');
      
      // Solicitar permisos básicos
      _requestPermissions();
      
      // SOLICITAR AUTO-INICIO LA PRIMERA VEZ (para Oppo/Xiaomi)
      await _requestAutoStartPermissionFirstTime();
      
    } catch (e) {
      debugPrint('❌ Error inicializando NotificationService: $e');
      rethrow;
    }
  }

  /// Solicita el permiso de Auto-inicio solo la primera vez que se abre la app
  Future<void> _requestAutoStartPermissionFirstTime() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final alreadyRequested = prefs.getBool(_autoStartRequestedKey) ?? false;

      if (!alreadyRequested) {
        // Esperar un poco para no abrumar al usuario con permisos al inicio
        await Future.delayed(const Duration(seconds: 2));
        
        // Abrir la configuración de permisos automáticamente
        await _openAutoStartSettings();
        
        // Marcar como solicitado
        await prefs.setBool(_autoStartRequestedKey, true);
        debugPrint('✅ Solicitud de auto-inicio realizada (primera vez)');
      }
    } catch (e) {
      debugPrint('⚠️ Error solicitando auto-inicio: $e');
    }
  }

  /// Abre la configuración de auto-inicio del sistema
  Future<void> _openAutoStartSettings() async {
    try {
      // Intentar abrir la configuración de la app donde el usuario puede activar auto-inicio
      await Permission.ignoreBatteryOptimizations.request();
      
      // En algunos dispositivos (Oppo, Xiaomi), esto abrirá la configuración de la app
      // donde el usuario puede ver "Auto-inicio" y "Optimización de batería"
      debugPrint('✅ Abriendo configuración de permisos...');
    } catch (e) {
      debugPrint('⚠️ No se pudo abrir configuración de auto-inicio: $e');
    }
  }

  Future<void> _onNotificationTapped(NotificationResponse response) async {
    final String? payload = response.payload;
    
    if (response.notificationResponseType == NotificationResponseType.selectedNotificationAction) {
      if (response.actionId == 'CONFIRM') {
        debugPrint('✅ Usuario confirmó toma de medicamento: $payload');
      } else if (response.actionId == 'SNOOZE') {
        debugPrint('⏰ Usuario pospuso recordatorio: $payload');
      }
    } else {
      if (payload != null && payload.isNotEmpty && navigatorKey.currentState != null) {
        try {
          final recordatorio = await BaseDatosHelper.instance.obtenerRecordatorioPorId(payload);
          if (recordatorio != null) {
            navigatorKey.currentState?.push(
              MaterialPageRoute(
                builder: (context) => ReminderDetailScreen(recordatorio: recordatorio),
              ),
            );
          }
        } catch (e) {
          debugPrint('Error abriendo detalle: $e');
        }
      }
    }
  }

  Future<void> _requestPermissions() async {
    try {
      await [
        Permission.notification,
        Permission.scheduleExactAlarm,
      ].request();

      final androidImpl = _notificationsPlugin
          .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
      
      if (androidImpl != null) {
        await androidImpl.requestNotificationsPermission();
        await androidImpl.requestExactAlarmsPermission();
      }

      debugPrint('✅ Permisos básicos solicitados');
    } catch (e) {
      debugPrint('⚠️ Error solicitando permisos: $e');
    }
  }

  /// PROGRAMAR NOTIFICACIÓN PARA RECORDATORIO
  Future<void> scheduleNotification(
    int id,
    String title,
    String body,
    DateTime scheduledDate, {
    String? soundName,
    String? payload,
  }) async {
    if (!_isInitialized) await init();

    try {
      final int safeId = id.abs() % 2147483647;
      
      tz.TZDateTime tzDate = scheduledDate is tz.TZDateTime
          ? scheduledDate
          : tz.TZDateTime.from(scheduledDate, tz.local);

      final now = tz.TZDateTime.now(tz.local);
      if (tzDate.isBefore(now)) {
        debugPrint('⚠️ Fecha en el pasado, ajustando...');
        tzDate = now.add(const Duration(seconds: 2));
      }

      // CONFIGURACIÓN COMPATIBLE CON OEM
      final AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
        reminderChannelId,
        reminderChannelName,
        channelDescription: reminderChannelDesc,
        
        // IMPORTANCE HIGH (no MAX) - Evita bloqueo de OEM
        importance: Importance.high,
        priority: Priority.high,
        
        // SIN category: alarm ni audioAttributesUsage: alarm
        // Esto evita que Oppo/Xiaomi lo bloqueen como "alarma de sistema"
        
        // SONIDO - Intentamos reproducir, pero puede ser bloqueado por OEM
        playSound: true,
        sound: const RawResourceAndroidNotificationSound('alerta_grave'),
        
        // VIBRACIÓN FUERTE - Esto SÍ funcionará siempre
        enableVibration: true,
        vibrationPattern: Int64List.fromList([
          0, 800, 400, 800, 400, 800, 400, 800, 400, 800,
        ]),
        
        // COMPORTAMIENTO
        ongoing: false, // No "ongoing" para evitar ser identificada como alarma
        autoCancel: false,
        visibility: NotificationVisibility.public,
        
        // SIN fullScreenIntent - OEM lo bloquea en APKs no certificados
        
        // BOTONES DE ACCIÓN
        actions: const [
          AndroidNotificationAction(
            'CONFIRM',
            '✓ Tomé mi medicina',
            showsUserInterface: true,
            cancelNotification: true,
          ),
          AndroidNotificationAction(
            'SNOOZE',
            '⏰ Recordar en 10 min',
            showsUserInterface: false,
            cancelNotification: false,
          ),
        ],
        
        // ÍCONO Y ESTILO
        icon: '@mipmap/ic_launcher',
        largeIcon: const DrawableResourceAndroidBitmap('@mipmap/ic_launcher'),
        styleInformation: BigTextStyleInformation(
          body,
          contentTitle: title,
          summaryText: 'Recordatorio de Salud',
        ),
      );

      await _notificationsPlugin.zonedSchedule(
        safeId,
        title,
        body,
        tzDate,
        NotificationDetails(android: androidDetails),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        payload: payload,
      );

      debugPrint('✅ Notificación programada - ID: $safeId, Hora: $tzDate (modo compatible OEM)');
    } catch (e) {
      debugPrint('❌ Error programando notificación: $e');
      rethrow;
    }
  }

  Future<void> cancelNotification(int id) async {
    try {
      final int safeId = id.abs() % 2147483647;
      await _notificationsPlugin.cancel(safeId);
      debugPrint('✅ Notificación cancelada - ID: $safeId');
    } catch (e) {
      debugPrint('❌ Error cancelando notificación: $e');
    }
  }

  Future<void> cancelAllNotifications() async {
    try {
      await _notificationsPlugin.cancelAll();
      debugPrint('✅ Todas las notificaciones canceladas');
    } catch (e) {
      debugPrint('❌ Error cancelando todas las notificaciones: $e');
    }
  }

  Future<Map<String, bool>> checkPermissions() async {
    return {
      'notification': await Permission.notification.isGranted,
      'exactAlarm': await Permission.scheduleExactAlarm.isGranted,
    };
  }
}
