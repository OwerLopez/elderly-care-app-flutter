import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import '../../core/app_theme.dart';
import 'contacts_screen.dart';
import 'settings_screen.dart';
import 'informacion_medica_screen.dart';
import '../widgets/auth_wrapper.dart';
import '../../core/auth_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../viewmodels/reminder_view_model.dart';

import '../../core/ui_utils.dart';

// ... (Imports remain similar, remove unused if necessary)

class PerfilScreen extends StatefulWidget {
  const PerfilScreen({super.key});

  @override
  State<PerfilScreen> createState() => _PerfilScreenState();
}

class _PerfilScreenState extends State<PerfilScreen> {
  final ImagePicker _picker = ImagePicker();
  bool _subiendoFoto = false;

  Future<void> _cambiarFoto() async {
    try {
      final XFile? image = await _picker.pickImage(source: ImageSource.gallery, imageQuality: 70);
      if (image == null) return;

      setState(() => _subiendoFoto = true);
      
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        await user.updatePhotoURL(image.path);
        // El reload ayuda a que el streaming de auth detecte el cambio de datos locales
        await user.reload();
      }
      
      if (mounted) {
         UiUtils.mostrarAlerta(context, 'Foto Actualizada', 'Tu foto de perfil se ha cambiado con éxito.', esError: false);
         setState(() => _subiendoFoto = false);
      }
    } catch (e) {
      if (mounted) setState(() => _subiendoFoto = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<CuidadoViewModel>();
    final ac = viewModel.altoContraste;

    return Scaffold(
      backgroundColor: ac ? Colors.black : Colors.grey.shade50,
      appBar: AppBar(
        title: Text('Mi Perfil', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 24, color: ac ? Colors.white : Colors.black)),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: ac ? Colors.white : Colors.black,
        iconTheme: IconThemeData(color: ac ? Colors.white : Colors.black),
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        child: Column(
          children: [
            _construirAvatarPerfil(ac),
            const SizedBox(height: 32),
            
            // Sección Principal
            _construirSeccionTitulo('GESTIÓN PERSONAL', ac),
            _construirContenedorOpcionesPremium([
              _construirOpcionPremium(
                icon: Icons.people_alt_rounded, 
                color: Colors.blue, 
                title: 'Red de Apoyo', 
                subtitle: 'Tus contactos de confianza',
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const ContactsScreen())),
                ac: ac
              ),
              _construirSeparador(ac),
              _construirOpcionPremium(
                icon: Icons.assignment_ind_rounded, 
                color: Colors.green, 
                title: 'Información Médica', 
                subtitle: 'Tu ficha técnica de salud',
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const InformacionMedicaScreen())),
                ac: ac
              ),
            ], ac),

            const SizedBox(height: 24),
            _construirSeccionTitulo('CONFIGURACIÓN Y FAMILIA', ac),
             _construirContenedorOpcionesPremium([
              _construirOpcionPremium(
                icon: Icons.settings_rounded, 
                color: Colors.orange, 
                title: 'Ajustes de la App', 
                subtitle: 'Accesibilidad y avisos',
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const SettingsScreen())),
                ac: ac
              ),
               _construirSeparador(ac),
              _construirOpcionPremium(
                icon: Icons.qr_code_scanner_rounded, 
                color: Colors.purple, 
                title: 'Vincular Familiar', 
                subtitle: 'Conectar con un cuidador',
                onTap: () => _mostrarDialogoCuidador(context),
                ac: ac
              ),
            ], ac),

            const SizedBox(height: 24),
            _construirSeccionVinculacion(context, ac),
            
            const SizedBox(height: 32),
            _construirBotonCerrarSesion(ac),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _construirSeccionTitulo(String titulo, bool ac) {
    return Padding(
      padding: const EdgeInsets.only(left: 12, bottom: 8),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(titulo, style: TextStyle(color: ac ? Colors.white70 : Colors.grey.shade600, fontSize: 13, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
      ),
    );
  }

  Widget _construirContenedorOpcionesPremium(List<Widget> children, bool ac) {
    return Container(
      decoration: BoxDecoration(
        color: ac ? Colors.grey.shade900 : Colors.white,
        borderRadius: BorderRadius.circular(30),
        border: ac ? Border.all(color: Colors.white24, width: 2) : Border.all(color: Colors.blue.shade50, width: 1.5),
        boxShadow: ac ? [] : [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 20, offset: const Offset(0, 10))],
      ),
      child: Column(children: children),
    );
  }

  Widget _construirSeparador(bool ac) {
    return Divider(height: 1, indent: 64, endIndent: 24, color: ac ? Colors.white24 : Colors.grey.shade100);
  }

  Widget _construirOpcionPremium({required IconData icon, required Color color, required String title, required String subtitle, required VoidCallback onTap, required bool ac}) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      leading: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: ac ? Colors.black : color.withOpacity(0.1), borderRadius: BorderRadius.circular(16), border: ac ? Border.all(color: color, width: 2) : null),
        child: Icon(icon, color: color, size: 28),
      ),
      title: Text(title, style: TextStyle(fontWeight: FontWeight.w900, fontSize: 17, color: ac ? Colors.white : Colors.black87)),
      subtitle: Text(subtitle, style: TextStyle(color: ac ? Colors.white70 : Colors.grey.shade600, fontSize: 13, fontWeight: FontWeight.w500)),
      trailing: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(color: ac ? Colors.white12 : Colors.grey.shade50, shape: BoxShape.circle),
        child: Icon(Icons.chevron_right_rounded, size: 20, color: ac ? Colors.white : Colors.grey.shade400),
      ),
      onTap: onTap,
    );
  }

  Widget _construirAvatarPerfil(bool ac) {
    final user = FirebaseAuth.instance.currentUser;
    final nombre = user?.displayName ?? 'Usuario';
    final email = user?.email ?? '';
    final fotoUrl = user?.photoURL;

    return Column(
      children: [
        GestureDetector(
          onTap: _cambiarFoto,
          child: Stack(
            alignment: Alignment.bottomRight,
            children: [
               Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  shape: BoxShape.circle, 
                  color: ac ? Colors.grey.shade900 : Colors.white, 
                  boxShadow: ac ? [] : [BoxShadow(color: Colors.blue.withOpacity(0.15), blurRadius: 30, offset: const Offset(0, 10))],
                  border: Border.all(color: ac ? Colors.white : Colors.white, width: 4),
                ),
                child: CircleAvatar(
                  radius: 65, 
                  backgroundColor: ac ? Colors.black : Colors.blue.shade50,
                  backgroundImage: fotoUrl != null 
                    ? (fotoUrl.startsWith('http') ? NetworkImage(fotoUrl) : FileImage(File(fotoUrl)) as ImageProvider)
                    : null,
                  child: fotoUrl == null || _subiendoFoto
                    ? (_subiendoFoto ? const CircularProgressIndicator() : Icon(Icons.person_rounded, size: 60, color: ac ? Colors.white24 : Colors.blue.shade200)) 
                    : null,
                ),
              ),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: Colors.blue.shade600, shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 4)),
                child: const Icon(Icons.camera_alt_rounded, color: Colors.white, size: 22),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        Text(nombre, style: TextStyle(fontSize: 32, fontWeight: FontWeight.w900, letterSpacing: -0.8, color: ac ? Colors.white : Colors.black, height: 1.0)),
        const SizedBox(height: 4),
        if (email.isNotEmpty)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(color: ac ? Colors.white12 : Colors.blue.shade50.withOpacity(0.5), borderRadius: BorderRadius.circular(15)),
            child: Text(email, style: TextStyle(color: ac ? Colors.white70 : Colors.blue.shade700, fontSize: 14, fontWeight: FontWeight.bold)),
          ),
      ],
    );
  }

  Widget _construirSeccionVinculacion(BuildContext context, bool ac) {
    final viewModel = context.watch<CuidadoViewModel>();
    final miCodigo = viewModel.codigoVinculacion; 

    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        gradient: ac ? null : LinearGradient(colors: [Colors.purple.shade500, Colors.purple.shade800], begin: Alignment.topLeft, end: Alignment.bottomRight),
        color: ac ? Colors.purple.shade900 : null,
        borderRadius: BorderRadius.circular(35),
        border: ac ? Border.all(color: Colors.purple.shade200, width: 2) : null,
        boxShadow: ac ? [] : [BoxShadow(color: Colors.purple.withOpacity(0.35), blurRadius: 30, offset: const Offset(0, 15))],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.verified_user_rounded, color: Colors.white, size: 24),
              const SizedBox(width: 12),
              const Text('TU CÓDIGO DE FAMILIA', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 13, letterSpacing: 1.8, color: Colors.white)),
            ],
          ),
          const SizedBox(height: 20),
          if (miCodigo == null || miCodigo.isEmpty)
             ElevatedButton(
               onPressed: () {
                 viewModel.publicarCodigoVinculacion();
                 UiUtils.mostrarAlerta(context, 'Generando...', 'Creando tu código único.', esError: false);
               }, 
               style: ElevatedButton.styleFrom(
                 backgroundColor: Colors.white, 
                 foregroundColor: Colors.purple,
                 shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                 padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 18),
               ),
               child: const Text("DESCUBRIR MI CÓDIGO", style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
             )
          else
            GestureDetector(
              onTap: () {
                 Clipboard.setData(ClipboardData(text: miCodigo));
                 UiUtils.mostrarAlerta(context, '¡Éxito!', 'Código copiado para enviar.', esError: false);
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(20), border: Border.all(color: Colors.white30, width: 2)),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(miCodigo, style: const TextStyle(fontSize: 36, fontWeight: FontWeight.w900, letterSpacing: 6, color: Colors.white)),
                    const SizedBox(width: 16),
                    const Icon(Icons.copy_rounded, color: Colors.white, size: 24),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 20),
          const Text('Con este código tus seres queridos podrán cuidar de ti remotamente.', textAlign: TextAlign.center, style: TextStyle(fontSize: 14, color: Colors.white, fontWeight: FontWeight.w500, height: 1.4)),
        ],
      ),
    );
  }
  
  Widget _construirBotonCerrarSesion(bool ac) {
    return TextButton.icon(
      onPressed: () async {
        // Confirmación
        showDialog(
          context: context,
          builder: (c) => AlertDialog(
            title: const Text('¿Cerrar Sesión?'),
            content: const Text('Tendrás que ingresar tus datos nuevamente.'),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            actions: [
              TextButton(onPressed: () => Navigator.pop(c), child: const Text('CANCELAR', style: TextStyle(color: Colors.grey))),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
                onPressed: () async {
                  Navigator.pop(c);
                  await AuthService().signOut();
                  if (mounted) {
                    Navigator.of(context).pushAndRemoveUntil(
                      MaterialPageRoute(builder: (context) => const AuthWrapper()),
                      (route) => false,
                    );
                  }
                },
                child: const Text('CERRAR SESIÓN'),
              )
            ],
          )
        );
      },
      icon: Icon(Icons.logout_rounded, color: Colors.red.shade400, size: 20),
      label: Text('Cerrar sesión en este dispositivo', style: TextStyle(color: Colors.red.shade400, fontWeight: FontWeight.w600)),
    );
  }

  void _mostrarDialogoCuidador(BuildContext context) {
    final controller = TextEditingController();
    final viewModel = context.read<CuidadoViewModel>();

    // Usamos el diálogo nativo pero limpio, UiUtils es para alertas.
    // Un Modal Bottom Sheet sería más moderno para input.
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom + 24, top: 24, left: 24, right: 24),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('Modo Cuidador', textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 22)),
            const SizedBox(height: 8),
            const Text('Ingresa el código del familiar (6 caracteres)', textAlign: TextAlign.center, style: TextStyle(color: Colors.grey)),
            const SizedBox(height: 24),
            TextField(
              controller: controller,
              textCapitalization: TextCapitalization.characters,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 24, letterSpacing: 4, fontWeight: FontWeight.bold),
              decoration: InputDecoration(
                hintText: 'ABCD12',
                hintStyle: TextStyle(color: Colors.grey.shade300),
                filled: true,
                fillColor: Colors.grey.shade50,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                contentPadding: const EdgeInsets.symmetric(vertical: 20),
              ),
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: () async {
                 final codigo = controller.text.trim().toUpperCase();
                 if (codigo.length < 3) return;
                 Navigator.pop(context);

                 bool exito = await viewModel.vincularPaciente(codigo);
                 if (mounted) {
                   if (exito) {
                     UiUtils.mostrarAlerta(context, 'Vinculado', 'Ahora estás conectado con tu familiar.', esError: false);
                   } else {
                     UiUtils.mostrarAlerta(context, 'Error', 'Código no válido o no encontrado.', esError: true);
                   }
                 }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.purple,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 18),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              child: const Text('CONECTAR FAMILIAR', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }
}
