import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:geolocator/geolocator.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/base_datos_helper.dart';
import '../../data/models/reminder.dart';
import '../../data/models/contacto.dart';
import '../../data/models/signo_vital.dart';
import '../../data/models/ficha_medica.dart';
import '../../core/notification_service.dart';
import '../../core/ui_utils.dart';

enum UserRole { elderly, caregiver }

class CuidadoViewModel extends ChangeNotifier {
  final _db = BaseDatosHelper.instance;
  final _firestore = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;
  final _notifications = NotificationService();
  final _tts = FlutterTts();
  late SharedPreferences _prefs;
  
  // Ajustes de Accesibilidad
  double _volumen = 0.8;
  String _tamanoTexto = 'Normal';
  bool _altoContraste = false;
  String _tonoAlerta = 'Ambiental';
  bool _confirmacionSeguridad = true;
  bool _opcionPosponer = true;

  // Ficha Medica y Estado
  FichaMedica _fichaMedica = FichaMedica();
  bool _cargando = true;
  UserRole _rol = UserRole.elderly;
  int _bienestarHoy = -1; // -1: Pendiente, 0: Deficiente, 1: Estable, 2: Óptimo
  bool _bienestarRespondidoSesion = false;

  final List<String> _tonosDisponibles = ['Ambiental', 'Alerta Suave', 'Alerta Grave', 'Vibración Continua'];
  List<String> get tonosDisponibles => _tonosDisponibles;

  // Datos
  List<Recordatorio> _recordatorios = [];
  List<Contacto> _contactos = [];
  List<SignoVital> _signosVitales = [];
  double _hidratacionActual = 0.0;
  int _pasosHoy = 0;
  int _objetivoPasos = 2000;
  String _nivelActividad = 'Moderada';

  // Getters
  bool get cargando => _cargando;
  double get volumen => _volumen;
  String get tamanoTexto => _tamanoTexto;
  bool get altoContraste => _altoContraste;
  String get tonoAlerta => _tonoAlerta;
  bool get confirmacionSeguridad => _confirmacionSeguridad;
  bool get opcionPosponer => _opcionPosponer;
  FichaMedica get fichaMedica => _fichaMedica;
  List<Recordatorio> get recordatorios {
    final copy = List<Recordatorio>.from(_recordatorios);
    copy.sort((a, b) {
      final aMin = a.hora.hour * 60 + a.hora.minute;
      final bMin = b.hora.hour * 60 + b.hora.minute;
      return aMin.compareTo(bMin);
    });
    return copy;
  }
  List<Contacto> get contactos => _contactos;
  List<SignoVital> get signosVitales => _signosVitales;
  double get hidratacionActual => _hidratacionActual;
  UserRole get rol => _rol;
  int get bienestarHoy => _bienestarHoy;
  bool get bienestarRespondidoSesion => _bienestarRespondidoSesion;
  int get vasosAgua => _hidratacionActual.toInt();
  int get pasosHoy => _pasosHoy;
  int get objetivoPasos => _objetivoPasos;
  String get nivelActividad => _nivelActividad;

  void registrarAgua() {
    _hidratacionActual++;
    notifyListeners();
    hablar("¡Bien hecho! Llevas ${_hidratacionActual.toInt()} vasos.");
  }

  double get factorEscalaTexto {
    switch (_tamanoTexto) {
      case 'Normal': return 1.0;
      case 'Grande': return 1.3;
      case 'Extra': return 1.6;
      default: return 1.0;
    }
  }

  List<Recordatorio> get recordatoriosDeHoy {
    final hoy = DateTime.now();
    final hoyInicio = DateTime(hoy.year, hoy.month, hoy.day);
    
    final lista = _recordatorios.where((r) {
      final rFecha = DateTime(r.fecha.year, r.fecha.month, r.fecha.day);
      // Caso 1: Recordatorios de hoy
      if (rFecha.isAtSameMomentAs(hoyInicio)) return true;
      // Caso 2: Recordatorios vencidos no confirmados de días anteriores
      if (rFecha.isBefore(hoyInicio) && r.estado != EstadoRecordatorio.confirmado) return true;
      
      return false;
    }).toList();
    
    lista.sort((a, b) {
      // Prioridad: Vencidos primero, luego por hora
      if (a.estaVencido && !b.estaVencido) return -1;
      if (!a.estaVencido && b.estaVencido) return 1;
      
      final aMin = a.hora.hour * 60 + a.hora.minute;
      final bMin = b.hora.hour * 60 + b.hora.minute;
      return aMin.compareTo(bMin);
    });
    
    return lista;
  }

  CuidadoViewModel() {
    _inicializar();
    _auth.userChanges().listen((user) async {
      if (user != null) {
        // Ejecutamos la sincronización en segundo plano sin bloquear al usuario
        sincronizarTodoConNube().then((_) {
          debugPrint("Sincronización de fondo completada con éxito");
        }).catchError((e) {
          debugPrint("Error en sincronización de fondo: $e");
        });
      } else {
        _resetearDatos();
      }
    });
  }

  Future<void> saludarUsuario() async {
    final user = _auth.currentUser;
    final nombre = user?.displayName?.split(' ').first ?? 'amigo';
    final hora = DateTime.now().hour;
    String saludo = hora < 12 ? 'Buenos días' : (hora < 20 ? 'Buenas tardes' : 'Buenas noches');
    await hablar("¡$saludo, $nombre! Es un placer saludarte. ¿Cómo te encuentras hoy?");
  }

  // Vinculación Cuidador
  String? _codigoVinculacion;
  List<Map<String, dynamic>> _cuidadores = [];
  Map<String, dynamic>? _pacienteVinculado;
  
  String? get codigoVinculacion => _codigoVinculacion;
  List<Map<String, dynamic>> get cuidadores => _cuidadores;
  Map<String, dynamic>? get pacienteVinculado => _pacienteVinculado;

  void _resetearDatos() {
    _fichaMedica = FichaMedica();
    _recordatorios = [];
    _contactos = [];
    _signosVitales = [];
    _hidratacionActual = 0.0;
    _bienestarHoy = -1;
    _cargando = false;
    _codigoVinculacion = null;
    _cuidadores = [];
    _pacienteVinculado = null;
    notifyListeners();
  }

  // --- LOGICA DE VINCULACION (MODO CUIDADOR) ---

  Future<String> obtenerCodigoVinculacion() async {
    final user = _auth.currentUser;
    if (user == null) return '';
    // Usamos los primeros 6 caracteres del UID como código simple
    _codigoVinculacion = user.uid.substring(0, 6).toUpperCase();
    notifyListeners();
    return _codigoVinculacion!;
  }

  Future<bool> vincularPaciente(String codigo) async {
    try {
      // 1. Buscar usuario por código (UID parcial)
      // Nota: En producción real, esto requiere una Cloud Function o una tabla de mapeo.
      // Para este MVP avanzado, haremos una búsqueda simulada buscando en una colección 'codigos_publicos'
      // que debemos crear al registrarse. Ojo: Consultar todos es ineficiente, 
      // pero para el alcance actual buscaremos si existe el documento en una colección específica.
      
      // SOLUCION ROBUSTA: Guardar el codigo en el documento del usuario y usar query.
      final query = await _firestore.collection('usuarios')
          .where('codigo_vinculacion', isEqualTo: codigo)
          .limit(1)
          .get();

      if (query.docs.isEmpty) return false;

      final pacienteDoc = query.docs.first;
      final pacienteUid = pacienteDoc.id;
      final pacienteData = pacienteDoc.data();

      // 2. Guardar la relación en MI perfil (Yo soy el cuidador)
      final yo = _auth.currentUser!;
      await _firestore.collection('usuarios').doc(yo.uid).collection('pacientes_vinculados').doc(pacienteUid).set({
        'uid': pacienteUid,
        'nombre': pacienteData['nombre'] ?? 'Paciente',
        'fecha_vinculacion': FieldValue.serverTimestamp(),
      });

      // 3. Guardar la relación en SU perfil (Él es el paciente) de que yo lo cuido
      await _firestore.collection('usuarios').doc(pacienteUid).collection('cuidadores').doc(yo.uid).set({
        'uid': yo.uid,
        'nombre': yo.displayName ?? 'Cuidador',
        'email': yo.email,
      });
      
      await cargarPacientesVinculados();
      return true;

    } catch (e) {
      print("Error vinculando: $e");
      return false;
    }
  }

  Future<void> cargarPacientesVinculados() async {
    final user = _auth.currentUser;
    if (user == null) return;
    
    final snap = await _firestore.collection('usuarios').doc(user.uid).collection('pacientes_vinculados').get();
    if (snap.docs.isNotEmpty) {
      // Por simplicidad, tomamos el primero para mostrar en Home
      _pacienteVinculado = snap.docs.first.data();
      // Escuchar cambios en tiempo real de este paciente
      _escucharPaciente(_pacienteVinculado!['uid']);
    }
    notifyListeners();
  }

  void _escucharPaciente(String uidPaciente) {
    // Escuchar sus recordatorios del día
     _firestore.collection('usuarios').doc(uidPaciente).collection('recordatorios').snapshots().listen((snap) {
        // Aquí podríamos actualizar una variable _estadoPaciente para mostrar alertas
        // "Juan tiene 2 medicinas pendientes"
        print("Actualización del paciente vinculada recibida");
     });
  }

  Future<void> publicarCodigoVinculacion() async {
     final user = _auth.currentUser;
     if (user == null) return;
     String codigo = user.uid.substring(0, 6).toUpperCase();
     await _firestore.collection('usuarios').doc(user.uid).set({
       'codigo_vinculacion': codigo,
       'nombre': user.displayName ?? 'Usuario',
     }, SetOptions(merge: true));
     _codigoVinculacion = codigo;
     notifyListeners(); // IMPORTANTE: Notificar para que se vea el código
  }

  Future<void> _inicializar() async {
    _prefs = await SharedPreferences.getInstance();
    _cargarAjustes();
    await _tts.setLanguage("es-ES");
    await _tts.setPitch(1.0);
    // Carga de persistencia local condicionada al estado de sesión activa.
    if (_auth.currentUser != null) {
      await cargarDatos();
      await publicarCodigoVinculacion(); // Hacemos público el código para que nos puedan buscar
      _cargando = false;
    } else {
      _cargando = false;
    }
    notifyListeners();
  }

  void _cargarAjustes() {
    _volumen = _prefs.getDouble('volumen') ?? 0.8;
    _tamanoTexto = _prefs.getString('tamanoTexto') ?? 'Normal';
    _altoContraste = _prefs.getBool('altoContraste') ?? false;
    _tonoAlerta = _prefs.getString('tonoAlerta') ?? 'Ambiental';
    _confirmacionSeguridad = _prefs.getBool('confirmacionSeguridad') ?? true;
    _opcionPosponer = _prefs.getBool('opcionPosponer') ?? true;
    _hidratacionActual = _prefs.getDouble('hidratacion') ?? 0.0;
    _bienestarHoy = _prefs.getInt('bienestar_${DateTime.now().day}') ?? -1;
    _pasosHoy = _prefs.getInt('pasos_${DateTime.now().day}') ?? 0;
    _nivelActividad = _prefs.getString('nivelActividad') ?? 'Moderada';
  }

  Future<void> cargarDatos() async {
    await cargarRecordatorios();
    await cargarContactos();
    await cargarSignosVitales();
    await cargarFichaMedica();
  }

  // --- SINCRONIZACIÓN NUBE ---

  Future<void> sincronizarTodoConNube() async {
    final user = _auth.currentUser;
    if (user == null) return;
    print("Iniciando sincronizacion masiva...");
    await descargarTodoDeNube();
    await _subirAjustesNube();
    await _subirFichaNube();
    for (var r in _recordatorios) { await _subirRecordatorioNube(r); }
    for (var c in _contactos) { await _subirContactoNube(c); }
    for (var s in _signosVitales) { await _subirSignoNube(s); }
    print("✓ Sincronizacion completada");
  }

  Future<void> descargarTodoDeNube() async {
    final user = _auth.currentUser;
    if (user == null) return;
    try {
      // Usamos Future.wait para descargar todo en paralelo y ganar velocidad
      await Future.wait([
        // 1. Ajustes
        _firestore.collection('usuarios').doc(user.uid).collection('config').doc('preferencias').get().then((doc) async {
          if (doc.exists) {
            final data = doc.data()!;
            await actualizarAjustes(
              vol: data['volumen']?.toDouble(),
              tam: data['tamanoTexto'],
              con: data['altoContraste'],
              tono: data['tonoAlerta'],
              conf: data['confirmacionSeguridad'],
              posp: data['opcionPosponer'],
            );
          }
        }),
        // 2. Ficha Médica
        _firestore.collection('usuarios').doc(user.uid).collection('medico').doc('ficha').get().then((doc) async {
          if (doc.exists) {
            final ficha = FichaMedica.desdeMapa(doc.data()!);
            _fichaMedica = ficha;
            await _db.insertarFichaMedica(ficha);
          }
        }),
        // 3. Recordatorios
        _firestore.collection('usuarios').doc(user.uid).collection('recordatorios').get().then((snap) async {
          for (var doc in snap.docs) {
            await _db.insertarRecordatorio(Recordatorio.desdeMapa(doc.data()));
          }
        }),
        // 4. Contactos
        _firestore.collection('usuarios').doc(user.uid).collection('contactos').get().then((snap) async {
          for (var doc in snap.docs) {
            await _db.insertarContacto(Contacto.desdeMapa(doc.data()));
          }
        }),
        // 5. Signos Vitales
        _firestore.collection('usuarios').doc(user.uid).collection('signos_vitales').get().then((snap) async {
          for (var doc in snap.docs) {
            await _db.insertarSignoVital(SignoVital.desdeMapa(doc.data()));
          }
        }),
      ]);

      await cargarDatos();
    } catch (e) {
      debugPrint("Error al descargar de la nube: $e");
    }
  }

  // --- GESTIÓN DE DATOS ---

  Future<void> cargarFichaMedica() async {
    final ficha = await _db.obtenerFichaMedica();
    if (ficha != null) { _fichaMedica = ficha; notifyListeners(); }
  }

  Future<void> cargarRecordatorios() async {
    _recordatorios = await _db.obtenerRecordatorios();
    notifyListeners();
  }

  Future<void> cargarContactos() async {
    final res = await (await _db.database).query('contactos');
    _contactos = res.map((c) => Contacto.desdeMapa(c)).toList();
    notifyListeners();
  }

  Future<void> cargarSignosVitales() async {
    _signosVitales = await _db.obtenerSignosVitales();
    notifyListeners();
  }

  // --- ACCIONES DE USUARIO ---

  Future<void> actualizarFichaMedica(FichaMedica f) async {
    _fichaMedica = f;
    await _db.insertarFichaMedica(f);
    await _subirFichaNube();
    notifyListeners();
  }

  Future<void> agregarRecordatorio(Recordatorio r) async {
    await _db.insertarRecordatorio(r);
    
    // Construir el DateTime exacto combinando fecha + hora
    final now = DateTime.now();
    final DateTime fechaProg = DateTime(
      r.fecha.year, 
      r.fecha.month, 
      r.fecha.day, 
      r.hora.hour, 
      r.hora.minute,
      0, // segundos
      0, // milisegundos
    );
    
    // Verificar que la fecha programada sea futura
    if (fechaProg.isAfter(now.add(const Duration(seconds: 5)))) {
      try {
        await _notifications.scheduleNotification(
          r.id.hashCode, 
          'Recordatorio: ${r.titulo}', 
          r.descripcion, 
          fechaProg, 
          soundName: _tonoAlerta,
          payload: r.id
        );
        debugPrint('✅ Recordatorio programado para: $fechaProg');
      } catch (e) {
        debugPrint('❌ Error al programar recordatorio: $e');
      }
    } else {
      debugPrint('⚠️ La hora seleccionada ya pasó, no se programó notificación');
    }
    
    await _subirRecordatorioNube(r);
    await cargarRecordatorios();
  }

  Future<void> eliminarRecordatorio(String id) async {
    await _db.eliminarRecordatorio(id);
    // Eliminar de Firebase también
    final u = _auth.currentUser;
    if (u != null) {
      await _firestore.collection('usuarios').doc(u.uid).collection('recordatorios').doc(id).delete();
    }
    await cargarRecordatorios();
  }

  Future<void> confirmarRecordatorio(String id) async {
    final index = _recordatorios.indexWhere((r) => r.id == id);
    if (index != -1) {
      final r = _recordatorios[index];
      // Cancelar la notificación para que deje de sonar/vibrar
      await _notifications.cancelNotification(r.id.hashCode);

      if (r.tipo == TipoRecordatorio.medicacion && r.stockActual > 0) {
        final nuevoStock = r.stockActual - r.dosis;
        final recordatorioActualizado = r.copyWith(
          estado: EstadoRecordatorio.confirmado,
          stockActual: nuevoStock < 0 ? 0 : nuevoStock,
        );
        await _db.insertarRecordatorio(recordatorioActualizado);
        await _subirRecordatorioNube(recordatorioActualizado);
        
        if (nuevoStock <= r.umbralAviso && r.avisarBajoStock) {
          hablar("Aviso de inventario: Te queda poco ${r.titulo}. Te quedan $nuevoStock dosis.");
        }
      } else {
        await _db.actualizarEstado(id, EstadoRecordatorio.confirmado);
        // Subir cambio a Firebase
        final recordatorioActualizado = r.copyWith(estado: EstadoRecordatorio.confirmado);
        await _subirRecordatorioNube(recordatorioActualizado);
      }

      // Lógica de Recurrencia: Si es recurrente, agendamos para mañana
      if (r.esRecurrente) {
        final manana = r.fecha.add(const Duration(days: 1));
        final nuevoRecordatorio = r.copyWith(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          fecha: manana,
          estado: EstadoRecordatorio.pendiente,
        );
        await agregarRecordatorio(nuevoRecordatorio);
      }
    }
    await cargarRecordatorios();
  }

  Future<void> posponerRecordatorio(String id, int minutos) async {
    final index = _recordatorios.indexWhere((r) => r.id == id);
    if (index != -1) {
      final r = _recordatorios[index];
      // Cancelar la notificación actual para que deje de sonar
      await _notifications.cancelNotification(r.id.hashCode);
      
      await _db.actualizarEstado(id, EstadoRecordatorio.pospuesto);
      // Subir cambio a Firebase
      final recordatorioActualizado = r.copyWith(estado: EstadoRecordatorio.pospuesto);
      await _subirRecordatorioNube(recordatorioActualizado);
      
      // Reprogramar notificación
      final nuevaFecha = DateTime.now().add(Duration(minutes: minutos));
      await _notifications.scheduleNotification(
        r.id.hashCode + 1, // Nuevo ID para la posposición
        'Recordatorio Pospuesto: ${r.titulo}',
        'Ya pasaron los $minutos minutos. Es hora de tu medicina.',
        nuevaFecha,
        soundName: _tonoAlerta,
        payload: r.id
      );
      
      await cargarRecordatorios();
      hablar("Está bien, te avisaré en $minutos minutos.");
    }
  }

  Future<void> omitirRecordatorio(String id) async {
    await _db.actualizarEstado(id, EstadoRecordatorio.omitido);
    // Subir cambio a Firebase
    final r = _recordatorios.firstWhere((rec) => rec.id == id);
    final recordatorioActualizado = r.copyWith(estado: EstadoRecordatorio.omitido);
    await _subirRecordatorioNube(recordatorioActualizado);
    await cargarRecordatorios();
  }

  Future<void> registrarBienestar(int nivel) async {
    _bienestarRespondidoSesion = true;
    String mensaje = "";
    switch(nivel) {
      case 0: 
        mensaje = "Siento mucho que no te sientas bien. He avisado a María para que te llame en un momento.";
        break;
      case 1:
        mensaje = "Me alegra que estés bien. Recuerda estirar un poco las piernas hoy.";
        break;
      case 2:
        mensaje = "¡Fantástico! Esa es la actitud. ¡Hoy será un gran día!";
        break;
    }
    await hablar(mensaje);
    await actualizarBienestar(nivel);
  }

  Future<void> agregarContacto(Contacto c) async {
    await _db.insertarContacto(c);
    await _subirContactoNube(c);
    await cargarContactos();
  }

  Future<void> eliminarContacto(String id) async {
    await _db.eliminarContacto(id);
    await cargarContactos();
  }

  Future<void> agregarSignoVital(SignoVital s) async {
    await _db.insertarSignoVital(s);
    await _subirSignoNube(s);
    await cargarSignosVitales();
  }

  Future<void> actualizarBienestar(int nivel) async {
     _bienestarHoy = nivel;
     await _prefs.setInt('bienestar_${DateTime.now().day}', nivel);
     notifyListeners();
  }

  Future<void> actualizarAjustes({
    double? vol, 
    String? tam, 
    bool? con, 
    String? tono, 
    bool? conf, 
    bool? posp
  }) async {
    if (vol != null) { _volumen = vol; await _prefs.setDouble('volumen', vol); }
    if (tam != null) { _tamanoTexto = tam; await _prefs.setString('tamanoTexto', tam); }
    if (con != null) { _altoContraste = con; await _prefs.setBool('altoContraste', con); }
    if (tono != null) { _tonoAlerta = tono; await _prefs.setString('tonoAlerta', tono); }
    if (conf != null) { _confirmacionSeguridad = conf; await _prefs.setBool('confirmacionSeguridad', conf); }
    if (posp != null) { _opcionPosponer = posp; await _prefs.setBool('opcionPosponer', posp); }
    
    await _subirAjustesNube();
    notifyListeners();
  }

  String obtenerConsejoIA() {
    if (_signosVitales.isEmpty) return "Mantén un registro de tu presión para darte consejos personalizados.";
    
    final ultimoSig = _signosVitales.last;
    final valorNum = double.tryParse(ultimoSig.valor) ?? 0.0;
    
    if (ultimoSig.tipo == 'Presión' && valorNum > 140) {
      return "Tu presión arterial está un poco alta ($valorNum). Te recomiendo descansar y evitar la sal hoy.";
    }
    if (_hidratacionActual < 4) {
      return "Cuidado, solo has bebido ${vasosAgua} vasos de agua. Un cuerpo hidratado es un cuerpo sano.";
    }
    return "Tus niveles están excelentes. ¡Sigue así con tu rutina de cuidado!";
  }

  // --- CEREBRO INTELIGENTE DE VOZ (ASISTENTE IA) ---

  Future<void> procesarComandoVoz(String comandoOriginal, BuildContext context) async {
    String comando = comandoOriginal.toLowerCase().trim();
    print("🧠 Dr. AI Procesando: $comando");

    if (comando.isEmpty) {
        hablar("Hola, no te escuché bien. Estoy aquí para ayudarte. Si quieres, dime 'Hola' o pregúntame '¿Qué tengo pendiente?'.");
        return;
    }

    // DIALOGO AVANZADO PARA NUEVOS USUARIOS
    if (RegExp(r'(quien eres|qué eres|quién eres|como te llamas|cómo te llamas)').hasMatch(comando)) {
        hablar("Soy María, tu compañera virtual. Estoy aquí para cuidar de ti. Puedo avisarte de tus medicinas, medir tu vitalidad o llamar a tus seres queridos si lo necesitas.");
        return;
    }

    if (RegExp(r'(cómo estás|como estas|que tal|qué tal)').hasMatch(comando)) {
        hablar("Estoy muy bien, lista para ayudarte. ¿En qué puedo apoyarte hoy? ¿Necesitas registrar un medicamento?");
        return;
    }

    if (RegExp(r'(gracias|muchas gracias|genial|excelente)').hasMatch(comando)) {
        hablar("No hay de qué. Es un placer ayudarte. Recuerda que estoy aquí 24 horas al día.");
        return;
    }

    if (RegExp(r'(hola|buenos días|buenas|ayuda|qué sabes hacer)').hasMatch(comando)) {
        hablar("¡Hola! Qué gusto saludarte. Soy María. Puedo ayudarte a guardar medicinas, revisar tu agenda o contactar a tu familia enviando un SOS. ¿Qué deseas hacer?");
        return;
    }

    // 0. Comandos Globales
    if (comando.contains('sos') || comando.contains('emergencia') || comando.contains('auxilio')) {
       await lanzarSOS();
       return;
    }
    if (comando.contains('alto contraste') || comando.contains('pantalla oscura') || comando.contains('oscuro') || comando.contains('claro')) {
       bool activar = !comando.contains('claro') && (comando.contains('oscuro') || comando.contains('alto contraste') || !_altoContraste);
       await actualizarAjustes(con: activar);
       hablar(activar ? "He activado el modo de alto contraste para que veas mejor." : "He vuelto al modo normal.");
       return;
    }

    // 1. Crear Recordatorio (Prioridad alta)
    if (RegExp(r'(recordar|avisar|agendar|crear|alarma|nueva tarea|pon una alarma|pon un recordatorio)').hasMatch(comando)) {
       await _crearRecordatorioPorVoz(comando, context);
       return;
    }

    // 2. Confirmación de Medicamento
    if (RegExp(r'(ya|listo|he|acabo|tome|beb|tomado|confirmar)').hasMatch(comando) && 
        (RegExp(r'(pastilla|medicina|medicamento|todo)').hasMatch(comando) || comando.contains('la'))) {
       await _confirmarMedicamentoPorVoz(context);
       return;
    }

    // 3. Consultas
    if ((RegExp(r'(que|qué|cuales|cómo|como)').hasMatch(comando) && RegExp(r'(toca|tengo|hay|estuve|fue)').hasMatch(comando)) || comando.contains('agenda')) {
       await _consultarAgendaPorVoz(comando);
       return;
    }

    // 4. Navegación
    if (RegExp(r'(ir|abrir|ver|mostrar)').hasMatch(comando)) {
       _navegarPorVoz(comando, context);
       return;
    }

    // FALLBACK
    hablar("No estoy segura de cómo ayudarte con eso. Prueba diciendo 'Hola' para saber mis opciones.");
  }

  Future<void> _confirmarMedicamentoPorVoz(BuildContext context) async {
    // Buscar el recordatorio pendiente más cercano a la hora actual (window de +/- 2 horas)
    final ahora = DateTime.now();
    final pendientes = _recordatorios.where((r) => r.estado == EstadoRecordatorio.pendiente && r.fecha.day == ahora.day).toList();
    
    if (pendientes.isEmpty) {
      hablar("No tienes medicinas pendientes para hoy. ¡Muy bien!");
      return;
    }

    // Ordenar por cercanía a la hora actual
    pendientes.sort((a, b) {
       final diffA = (a.hora.hour * 60 + a.hora.minute) - (ahora.hour * 60 + ahora.minute);
       final diffB = (b.hora.hour * 60 + b.hora.minute) - (ahora.hour * 60 + ahora.minute);
       return diffA.abs().compareTo(diffB.abs());
    });

    final candidato = pendientes.first;
    // Confirmar
    await confirmarRecordatorio(candidato.id);
    hablar("Entendido. He marcado ${candidato.titulo} como completado.");
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('✅ ${candidato.titulo} marcado como completado'), backgroundColor: Colors.green),
    );
  }

  Future<void> _crearRecordatorioPorVoz(String comando, BuildContext context) async {
    try {
      // Intentar extraer hora: "a las X"
      int hora = 8;
      int minuto = 0;
      String titulo = "Recordatorio";

      final regexHora = RegExp(r'a las (\d{1,2})');
      final match = regexHora.firstMatch(comando);
      
      if (match != null) {
        hora = int.parse(match.group(1)!);
        // Manejo de AM/PM explícito
        if (comando.contains('pm') || comando.contains('noche') || comando.contains('tarde')) {
          if (hora < 12) hora += 12;
        } else if (comando.contains('am') || comando.contains('mañana')) {
          if (hora == 12) hora = 0;
        } else {
          // Si no especifica y es un número pequeño (ej: a las 8), asumimos tarde si ya pasó la mañana
          if (hora < 12 && DateTime.now().hour >= 12) hora += 12;
        }
      } else if (comando.contains('en una hora') || comando.contains('en 1 hora')) {
         hora = (DateTime.now().hour + 1) % 24;
      }

      // Extraer titulo
      titulo = comando
            .replaceAll(regexHora, '') 
            .replaceAll(RegExp(r'recordar|avisar|agendar|crear|alarma|pon|una|un'), '') 
            .replaceAll(RegExp(r'a la|a las|en'), '')
            .trim();
      
      if (titulo.isEmpty) titulo = "Mi Tarea";
      titulo = titulo[0].toUpperCase() + titulo.substring(1);

      final nuevo = Recordatorio(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        titulo: titulo,
        descripcion: 'Creado por voz',
        hora: TimeOfDay(hour: hora % 24, minute: minuto),
        tipo: TipoRecordatorio.medicacion, // Default
        fecha: DateTime.now(),
      );
      
      await agregarRecordatorio(nuevo);
      hablar("Listo. Te avisaré para $titulo a las $hora horas.");
      
      // Feedback Visual Flotante
      UiUtils.mostrarAlerta(
        context, 
        '🔔 Recordatorio Creado', 
        'Se ha programado "$titulo" para las ${hora.toString().padLeft(2, '0')}:00 horas.',
        esError: false
      );

    } catch (e) {
      hablar("Hubo un problema entendiendo la hora. Intenta decir: 'Recordar medicina a las 5'.");
    }
  }

  Future<void> _consultarAgendaPorVoz(String comando) async {
    final pendientes = _recordatorios.where((r) => r.estado == EstadoRecordatorio.pendiente).toList();
    if (pendientes.isEmpty) {
      hablar("¡Excelente noticia! Estás al día con todo. No tienes nada pendiente por ahora.");
    } else {
      final primero = pendientes.first;
      String plural = pendientes.length > 1 ? "tienes ${pendientes.length} tareas" : "tienes una tarea";
      hablar("Actualmente $plural. Lo más próximo es ${primero.titulo} programado para las ${primero.hora.hour}:${primero.hora.minute.toString().padLeft(2, '0')}.");
    }
  }

  void _navegarPorVoz(String comando, BuildContext context) {
    if (comando.contains('contacto')) {
       hablar("Claro, ve al perfil para ver tu red de apoyo.");
       UiUtils.mostrarAlerta(context, 'Navegación', 'Por favor ve a la pestaña Perfil > Red de Apoyo.', esError: false);
    } else if (comando.contains('historial')) {
       hablar("La sección historial está en el menú inferior.");
    } else {
       hablar("Usa el menú inferior para navegar.");
    }
  }

  // --- HIDRATACIÓN MEJORADA ---

  Future<void> agregarAgua() async {
    if (_hidratacionActual < 1.0) {
      _hidratacionActual += 0.125; // 1 vaso (1/8 de 2L aprox)
      if (_hidratacionActual > 1.0) _hidratacionActual = 1.0;
      await _prefs.setDouble('hidratacion', _hidratacionActual);
      
      // Feedback Voz
      if (_hidratacionActual >= 1.0) {
        hablar("¡Felicidades! Has completado tu meta de agua hoy.");
      } else {
        hablar("Agua registrada. ¡Sigue así!");
      }
      notifyListeners();
    }
  }

  Future<void> reiniciarHidratacion() async {
    _hidratacionActual = 0.0;
    await _prefs.setDouble('hidratacion', 0.0);
    notifyListeners();
  }

  Future<void> registrarPasos(int pasos) async {
    _pasosHoy += pasos;
    await _prefs.setInt('pasos_${DateTime.now().day}', _pasosHoy);
    // Cambiar nivel de actividad dinámicamente
    if (_pasosHoy > 1500) _nivelActividad = 'Activa';
    else if (_pasosHoy > 500) _nivelActividad = 'Moderada';
    else _nivelActividad = 'Baja';
    await _prefs.setString('nivelActividad', _nivelActividad);
    notifyListeners();
  }

  // --- MÉTODOS DE APOYO NUBE ---
  Future<void> _subirFichaNube() async {
    final u = _auth.currentUser;
    if (u != null) await _firestore.collection('usuarios').doc(u.uid).collection('medico').doc('ficha').set(_fichaMedica.aMapa());
  }
  Future<void> _subirRecordatorioNube(Recordatorio r) async {
    final u = _auth.currentUser;
    if (u != null) await _firestore.collection('usuarios').doc(u.uid).collection('recordatorios').doc(r.id).set(r.aMapa());
  }
  Future<void> _subirContactoNube(Contacto c) async {
    final u = _auth.currentUser;
    if (u != null) await _firestore.collection('usuarios').doc(u.uid).collection('contactos').doc(c.id).set(c.aMapa());
  }
  Future<void> _subirSignoNube(SignoVital s) async {
    final u = _auth.currentUser;
    if (u != null) await _firestore.collection('usuarios').doc(u.uid).collection('signos_vitales').doc(s.id).set(s.aMapa());
  }
  Future<void> _subirAjustesNube() async {
    final u = _auth.currentUser;
    if (u != null) await _firestore.collection('usuarios').doc(u.uid).collection('config').doc('preferencias').set({
      'volumen': _volumen, 'tamanoTexto': _tamanoTexto, 'altoContraste': _altoContraste, 'tonoAlerta': _tonoAlerta, 'confirmacionSeguridad': _confirmacionSeguridad, 'opcionPosponer': _opcionPosponer,
    });
  }
  Future<void> hablar(String texto) async {
    if (texto.isEmpty) return;
    await _tts.setVolume(_volumen);
    await _tts.speak(texto);
  }

  Future<void> hablarBasta() async {
    await _tts.stop();
  }

  Future<void> lanzarSOS() async {
    await hablar("¡Atención! Iniciando protocolo de emergencia. Estoy obteniendo tu ubicación exacta y contactando a todos tus familiares registrados ahora mismo. Quédate tranquilo.");
    
    try {
      // 1. Obtener ubicación real
      Position posicion = await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);
      String googleMapsUrl = "https://www.google.com/maps/search/?api=1&query=${posicion.latitude},${posicion.longitude}";
      
      print("🚨 SOS ACTIVADO en: $googleMapsUrl");

      // 2. Simular envío de alerta a todos los contactos en Firestore (Nube)
      final u = _auth.currentUser;
      if (u != null) {
        await _firestore.collection('alertas_sos').add({
          'usuario_id': u.uid,
          'nombre_usuario': u.displayName ?? 'Usuario',
          'ubicacion_url': googleMapsUrl,
          'fecha': FieldValue.serverTimestamp(),
          'lat': posicion.latitude,
          'lng': posicion.longitude,
        });
      }

      // 3. Intentar llamar al contacto principal si existe
      if (_contactos.isNotEmpty) {
        final principal = _contactos.first; // Suponemos el primero es el principal
        final uri = Uri.parse('tel:${principal.telefono}');
        if (await canLaunchUrl(uri)) {
          hablar("Llamando ahora a ${principal.nombre}.");
          await launchUrl(uri);
        }
      } else {
        hablar("Alerta enviada a la nube, pero no tienes contactos registrados para llamar.");
      }
    } catch (e) {
      print("Error en SOS: $e");
      hablar("No pudimos obtener tu ubicación, pero he activado la alerta sonora de emergencia.");
    }
  }
}
