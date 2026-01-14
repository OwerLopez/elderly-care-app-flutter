import 'package:flutter/material.dart';
import '../../core/auth_service.dart';
import '../../core/ui_utils.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _auth = AuthService();
  final _nombreController = TextEditingController();
  final _emailController = TextEditingController();
  final _passController = TextEditingController();
  bool _cargando = false;

  void _registrar() async {
    if (_emailController.text.isEmpty || _passController.text.isEmpty || _nombreController.text.isEmpty) {
       UiUtils.mostrarAlerta(context, 'Faltan datos', 'Por favor completa todos los campos para continuar.', esError: true);
       return;
    }
    
    setState(() => _cargando = true);
    try {
      await _auth.registerWithEmail(_emailController.text, _passController.text, _nombreController.text);
      if (mounted) {
        Navigator.pop(context); // Volver al login/wrapper
        UiUtils.mostrarAlerta(context, '¡Bienvenido!', 'Tu cuenta ha sido creada exitosamente.', esError: false);
      }
    } catch (e) {
      if (mounted) {
         UiUtils.mostrarAlerta(context, 'Error de Registro', 'No pudimos crear tu cuenta. Verifica tu correo o intenta más tarde.\nDetalle: ${e.toString()}', esError: true);
      }
    } finally {
      if (mounted) setState(() => _cargando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.blue.shade600, // Fondo azul para extender header
      body: Stack(
        children: [
          // Fondo decorativo
          Positioned(
            top: -100,
            right: -100,
            child: Container(
              width: 300, height: 300,
              decoration: BoxDecoration(color: Colors.white.withOpacity(0.1), shape: BoxShape.circle),
            ),
          ),
          
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    // Cabecera Blanca sobre Azul
                    const Icon(Icons.person_add_rounded, color: Colors.white, size: 60),
                    const SizedBox(height: 16),
                    const Text('Únete a Nosotros', style: TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    const Text('Crea tu cuenta segura hoy mismo', style: TextStyle(color: Colors.white70, fontSize: 16)),
                    
                    const SizedBox(height: 32),
                    
                    // Tarjeta Flotante
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(30),
                        boxShadow: [
                          BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 20, offset: const Offset(0, 10))
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _construirCampo('Nombre completo', _nombreController, Icons.person_outline, false),
                          const SizedBox(height: 16),
                          _construirCampo('Correo electrónico', _emailController, Icons.email_outlined, false),
                          const SizedBox(height: 16),
                          _construirCampo('Contraseña', _passController, Icons.lock_outline, true),
                          const SizedBox(height: 32),
                          _construirBotonPrincipal('CREAR CUENTA', _registrar),
                          const SizedBox(height: 24),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Text('¿Ya tienes cuenta? ', style: TextStyle(color: Colors.grey)),
                              GestureDetector(
                                onTap: () => Navigator.pop(context),
                                child: const Text('Inicia Sesión', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.blue)),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          
          // Botón Atrás Flotante
          Positioned(
            top: 40, left: 20,
            child: SafeArea(
              child: IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _construirCampo(String hint, TextEditingController controller, IconData icono, bool esPassword) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(hint, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.black87)),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          obscureText: esPassword,
          style: const TextStyle(fontSize: 16),
          decoration: InputDecoration(
            hintText: hint,
            prefixIcon: Icon(icono, color: Colors.blue.shade300),
            filled: true,
            fillColor: Colors.grey.shade50,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
            contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
          ),
        ),
      ],
    );
  }

  Widget _construirBotonPrincipal(String texto, VoidCallback onPressed) {
    return ElevatedButton(
      onPressed: _cargando ? null : onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.blue.shade600,
        foregroundColor: Colors.white,
        minimumSize: const Size(double.infinity, 56),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        elevation: 0,
        shadowColor: Colors.blue.withOpacity(0.5),
      ),
      child: _cargando 
        ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
        : Text(texto, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, letterSpacing: 1.0)),
    );
  }
}
