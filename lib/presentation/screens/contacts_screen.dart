import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/app_theme.dart';
import '../viewmodels/reminder_view_model.dart';
import '../../data/models/contacto.dart';
import 'edit_contact_screen.dart';

class ContactsScreen extends StatefulWidget {
  const ContactsScreen({super.key});

  @override
  State<ContactsScreen> createState() => _ContactsScreenState();
}

class _ContactsScreenState extends State<ContactsScreen> {
  bool _estaEditando = false;

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<CuidadoViewModel>();
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text('Red de Apoyo', style: TextStyle(fontWeight: FontWeight.bold, color: theme.colorScheme.onSurface)),
        centerTitle: true,
        leading: IconButton(icon: Icon(Icons.arrow_back_ios_new, size: 20, color: theme.colorScheme.onSurface), onPressed: () => Navigator.pop(context)),
        actions: [
          TextButton(
            onPressed: () => setState(() => _estaEditando = !_estaEditando), 
            child: Text(_estaEditando ? 'Listo' : 'Editar', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.blue))
          )
        ],
        elevation: 0,
        backgroundColor: Colors.transparent,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          children: [
            const SizedBox(height: 12),
             _construirBannerPrivacidadPremium(isDark),
            const SizedBox(height: 24),
            if (viewModel.contactos.isEmpty)
              _construirEstadoVacio(context, theme)
            else
              ...viewModel.contactos.map((c) => _construirTarjetaContactoPremium(context, c, viewModel, theme)),
            const SizedBox(height: 24),
            _construirBotonAnadir(context, theme),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _construirEstadoVacio(BuildContext context, ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(color: theme.brightness == Brightness.dark ? Colors.grey.shade900 : Colors.grey.shade50, shape: BoxShape.circle),
            child: Icon(Icons.people_outline_rounded, size: 60, color: Colors.grey.shade300),
          ),
          const SizedBox(height: 16),
          const Text('Aún no tienes contactos', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.grey)),
          const Text('Añade a tus familiares o médicos.', style: TextStyle(color: Colors.grey)),
        ],
      ),
    );
  }

  Widget _construirBannerPrivacidadPremium(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? Colors.blue.shade900.withOpacity(0.3) : Colors.blue.shade50, 
        borderRadius: BorderRadius.circular(24), 
        border: Border.all(color: isDark ? Colors.blue.shade800 : Colors.blue.shade100, width: 2)
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: Colors.blue.shade600, shape: BoxShape.circle),
            child: const Icon(Icons.verified_user_rounded, color: Colors.white, size: 18),
          ),
          const SizedBox(width: 16),
          Expanded(child: Text('Tus contactos están seguros. Solo se utilizan para avisar en caso de que tú lo necesites.', style: TextStyle(fontSize: 14, color: isDark ? Colors.blue.shade100 : Colors.blue.shade800, fontWeight: FontWeight.bold, height: 1.3))),
        ],
      ),
    );
  }

  Widget _construirTarjetaContactoPremium(BuildContext context, Contacto c, CuidadoViewModel viewModel, ThemeData theme) {
    final isDark = theme.brightness == Brightness.dark;
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: isDark ? Colors.black : Colors.white,
        borderRadius: BorderRadius.circular(32),
        border: Border.all(color: isDark ? Colors.white24 : Colors.blue.shade50, width: 2),
        boxShadow: isDark ? [] : [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 20, offset: const Offset(0, 10))],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Stack(
                alignment: Alignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: isDark ? Colors.white24 : Colors.blue.shade100, width: 2)),
                    child: CircleAvatar(
                      radius: 35, 
                      backgroundColor: isDark ? Colors.grey.shade900 : Colors.blue.shade50,
                      backgroundImage: NetworkImage(c.imagenUrl ?? 'https://i.pravatar.cc/150?u=${c.id}'),
                      child: c.imagenUrl == null ? Icon(Icons.person_rounded, color: isDark ? Colors.white24 : Colors.blue.shade200, size: 35) : null,
                    ),
                  ),
                  if (_estaEditando)
                    Positioned(
                      top: 0, right: 0,
                      child: GestureDetector(
                        onTap: () => viewModel.eliminarContacto(c.id),
                        child: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle),
                          child: const Icon(Icons.close_rounded, color: Colors.white, size: 16),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(c.nombre, style: TextStyle(fontWeight: FontWeight.w900, fontSize: 22, color: isDark ? Colors.white : Colors.black87, height: 1.1)),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(color: isDark ? Colors.white10 : Colors.blue.shade50.withOpacity(0.5), borderRadius: BorderRadius.circular(10)),
                      child: Text(c.relacion.toUpperCase(), style: TextStyle(color: isDark ? Colors.white70 : Colors.blue.shade700, fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 1.0)),
                    ),
                  ],
                ),
              ),
              IconButton.filledTonal(
                icon: const Icon(Icons.edit_note_rounded, size: 26), 
                onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => EditContactScreen(contacto: c)))
              ),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => _realizarLlamada(c.telefono),
                  icon: const Icon(Icons.phone_forwarded_rounded),
                  label: const Text('LLAMAR'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isDark ? Colors.greenAccent : Colors.green.shade600, 
                    foregroundColor: isDark ? Colors.black : Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)), 
                    padding: const EdgeInsets.symmetric(vertical: 18), 
                    elevation: 4,
                    shadowColor: Colors.green.withOpacity(0.3),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => _enviarMensaje(c.telefono),
                  icon: const Icon(Icons.chat_bubble_rounded),
                  label: const Text('MENSAJE'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isDark ? Colors.white10 : Colors.blue.shade50, 
                    foregroundColor: isDark ? Colors.white : Colors.blue.shade700,
                    elevation: 0, 
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)), 
                    side: BorderSide(color: isDark ? Colors.white24 : Colors.blue.shade100, width: 2),
                    padding: const EdgeInsets.symmetric(vertical: 18)
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _realizarLlamada(String tel) async {
    final uri = Uri.parse('tel:$tel');
    try {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri);
      } else {
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('No se puede llamar al número: $tel')));
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Error al intentar realizar la llamada')));
    }
  }

  void _enviarMensaje(String tel) async {
    final uri = Uri.parse('sms:$tel');
    try {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri);
      } else {
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('No se puede enviar mensaje al número: $tel')));
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Error al enviar el mensaje')));
    }
  }

  Widget _construirBotonAnadir(BuildContext context, ThemeData theme) {
    bool isDark = theme.brightness == Brightness.dark;
    return InkWell(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const EditContactScreen())),
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 20),
        decoration: BoxDecoration(
          border: Border.all(color: isDark ? Colors.blue.shade200 : Colors.blue.shade100, width: 2, style: BorderStyle.solid),
          borderRadius: BorderRadius.circular(24),
          color: isDark ? Colors.black : Colors.blue.shade50.withOpacity(0.2),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.person_add_rounded, color: isDark ? Colors.blue.shade200 : Colors.blue.shade400),
            const SizedBox(width: 12),
            Text('Añadir nuevo contacto', style: TextStyle(color: isDark ? Colors.blue.shade200 : Colors.blue.shade700, fontWeight: FontWeight.bold, fontSize: 16)),
          ],
        ),
      ),
    );
  }
}
