import 'package:flutter/material.dart';
import '../../core/auth_service.dart';
import '../../core/ui_utils.dart';
import 'register_screen.dart';
import '../../core/app_theme.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _auth = AuthService();
  final _emailController = TextEditingController();
  final _passController = TextEditingController();
  bool _cargando = false;

  void _loginEmail() async {
    if (_emailController.text.isEmpty || _passController.text.isEmpty) return;
    
    setState(() => _cargando = true);
    try {
      await _auth.signInWithEmail(_emailController.text, _passController.text);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: ${e.toString()}'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _cargando = false);
    }
  }

  void _loginGoogle() async {
    setState(() => _cargando = true);
    try {
      await _auth.signInWithGoogle();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString().replaceAll('Exception: ', '')), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _cargando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        child: Container(
          constraints: BoxConstraints(minHeight: MediaQuery.of(context).size.height),
          child: Stack(
            children: [
              // 1. Fondo Decorativo Superior
              Container(
                height: MediaQuery.of(context).size.height * 0.40,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF1565C0), Color(0xFF42A5F5)], // Azul profundo a claro
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(60),
                    bottomRight: Radius.circular(60),
                  ),
                ),
              ),
              
              // 2. Contenido Principal - Scrollable independiente del fondo
              SafeArea(
                child: Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
                    child: Column(
                      children: [
                        const SizedBox(height: 20),
                        // Logo y Título
                        const Icon(Icons.favorite_rounded, color: Colors.white, size: 70),
                        const SizedBox(height: 12),
                        const Text('Cuidado Mayor', style: TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold, letterSpacing: 1.0)),
                        const Text('Tu salud, nuestra prioridad', style: TextStyle(color: Colors.white70, fontSize: 16)),
                        
                        const SizedBox(height: 30),
                        
                        // Tarjeta de Login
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
                              const Text('Bienvenido', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.black87), textAlign: TextAlign.center),
                              const SizedBox(height: 8),
                              const Text('Ingresa tus datos para continuar', style: TextStyle(color: Colors.grey), textAlign: TextAlign.center),
                              const SizedBox(height: 24),
                              _construirCampo('Correo electrónico', _emailController, Icons.email_outlined, false),
                              const SizedBox(height: 16),
                              _construirCampo('Contraseña', _passController, Icons.lock_outline, true),
                              Align(
                                alignment: Alignment.centerRight,
                                child: TextButton(
                                  onPressed: _recuperarPassword,
                                  child: const Text('¿Olvidaste tu contraseña?', style: TextStyle(color: Colors.blue, fontWeight: FontWeight.bold)),
                                ),
                              ),
                              const SizedBox(height: 20),
                              _construirBotonPrincipal('INICIAR SESIÓN', _loginEmail),
                              const SizedBox(height: 20),
                              const Row(
                                children: [
                                  Expanded(child: Divider()),
                                  Padding(padding: EdgeInsets.symmetric(horizontal: 16), child: Text('O continúa con', style: TextStyle(color: Colors.grey, fontSize: 12))),
                                  Expanded(child: Divider()),
                                ],
                              ),
                              const SizedBox(height: 20),
                              _construirBotonGoogle(),
                              const SizedBox(height: 20),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Text('¿Nuevo usuario? ', style: TextStyle(color: Colors.grey)),
                                  GestureDetector(
                                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const RegisterScreen())),
                                    child: const Text('Crear Cuenta', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.blue)),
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
            ],
          ),
        ),
      ),
    );
  }

  // Se eliminó _construirLogo() ya que ahora está integrado arriba

  Widget _construirCampo(String hint, TextEditingController controller, IconData icono, bool esPassword) {
    return TextField(
      controller: controller,
      obscureText: esPassword,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: Colors.grey.shade400),
        prefixIcon: Icon(icono, color: Colors.blue.shade300),
        filled: true,
        fillColor: Colors.grey.shade50,
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: Colors.grey.shade200)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: Colors.blue, width: 2)),
        contentPadding: const EdgeInsets.symmetric(vertical: 20),
      ),
    );
  }

  Widget _construirBotonPrincipal(String texto, VoidCallback onPressed) {
    return ElevatedButton(
      onPressed: _cargando ? null : onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        minimumSize: const Size(double.infinity, 60),
        elevation: 8,
        shadowColor: Colors.blue.withOpacity(0.5),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      child: _cargando 
        ? const SizedBox(height: 24, width: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 3))
        : Text(texto, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, letterSpacing: 1.0)),
    );
  }

  void _recuperarPassword() async {
    if (_emailController.text.isEmpty) {
      UiUtils.mostrarAlerta(context, 'Correo Requerido', 'Por favor escribe tu correo electrónico primero.', esError: false);
      return;
    }
    try {
      await _auth.sendPasswordResetEmail(_emailController.text);
      if (mounted) {
        UiUtils.mostrarAlerta(context, 'Correo Enviado', 'Te hemos enviado un enlace para recuperar tu contraseña.');
      }
    } catch (e) {
      if (mounted) {
        UiUtils.mostrarAlerta(context, 'Error', 'No pudimos enviar el correo. ${e.toString()}', esError: true);
      }
    }
  }

  Widget _construirBotonGoogle() {
    return OutlinedButton(
      onPressed: _cargando ? null : _loginGoogle,
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(double.infinity, 60),
        side: BorderSide(color: Colors.grey.shade300, width: 1.5),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        backgroundColor: Colors.white,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Image.network('https://upload.wikimedia.org/wikipedia/commons/5/53/Google_%22G%22_Logo.svg', height: 24, 
            errorBuilder: (context, error, stackTrace) => const Icon(Icons.account_circle, color: Colors.red)),
          const SizedBox(width: 12),
          const Text('Google', style: TextStyle(color: Colors.black87, fontSize: 16, fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}
