import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'core/app_theme.dart';
import 'core/notification_service.dart';
import 'presentation/viewmodels/reminder_view_model.dart';
import 'presentation/widgets/auth_wrapper.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

void main() async {
  try {
    WidgetsFlutterBinding.ensureInitialized();
    
    // Inicialización de Firebase primero
    await Firebase.initializeApp();
    
    // Inicialización de notificaciones (sin bloquear fatalmente el arranque si falla)
    try {
      await NotificationService().init();
    } catch (e) {
      debugPrint("Error inicializando notificaciones: $e");
    }

    await initializeDateFormatting('es', null);
    await initializeDateFormatting('es_ES', null);
    
    runApp(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => CuidadoViewModel()),
        ],
        child: const ElderlyCareApp(),
      ),
    );
  } catch (e) {
    debugPrint("Error crítico en main: $e");
    // Al menos mostramos algo si falla todo
    runApp(MaterialApp(home: Scaffold(body: Center(child: Text("Error al iniciar: $e")))));
  }
}

class ElderlyCareApp extends StatelessWidget {
  const ElderlyCareApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<CuidadoViewModel>(
      builder: (context, viewModel, child) {
        final theme = AppTheme.getTheme(viewModel.altoContraste);
        
        return MaterialApp(
          navigatorKey: navigatorKey,
          title: 'Cuidado Mayor',
          debugShowCheckedModeBanner: false,
          theme: theme,
          // Configuración de Localización
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: const [
            Locale('es', 'ES'),
            Locale('es', ''),
          ],
          locale: const Locale('es', 'ES'),
          builder: (context, child) {
            return MediaQuery(
              data: MediaQuery.of(context).copyWith(
                textScaleFactor: viewModel.factorEscalaTexto,
              ),
              child: child ?? const Scaffold(body: Center(child: CircularProgressIndicator())),
            );
          },
          home: const AuthWrapper(),
        );
      },
    );
  }
}
