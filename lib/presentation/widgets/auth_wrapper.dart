import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../screens/main_screen.dart';
import '../screens/login_screen.dart';
import '../../core/auth_service.dart';

import 'package:provider/provider.dart';
import '../screens/informacion_medica_screen.dart';
import '../viewmodels/reminder_view_model.dart';

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: AuthService().user,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }
        
        if (snapshot.hasData) {
          return Consumer<CuidadoViewModel>(
            builder: (context, viewModel, child) {
              if (viewModel.cargando) {
                return const Scaffold(body: Center(child: CircularProgressIndicator()));
              }

              // Verifica si la información médica esencial ha sido completada; de lo contrario, inicia el flujo de onboarding.
              if (viewModel.fichaMedica.estaVacia) {
                return const InformacionMedicaScreen(esOnboarding: true);
              }

              return const MainScreen();
            },
          );
        }
        
        return const LoginScreen();
      },
    );
  }
}
