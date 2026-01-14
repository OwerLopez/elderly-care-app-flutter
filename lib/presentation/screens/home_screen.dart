import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../core/app_theme.dart';
import '../../data/models/reminder.dart';
import '../viewmodels/reminder_view_model.dart';
import 'reminder_list_screen.dart';
import 'settings_screen.dart';
import 'reminder_detail_screen.dart';
import 'contacts_screen.dart';
import 'add_reminder_screen.dart';
import '../../core/voice_service.dart';
import 'package:firebase_auth/firebase_auth.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final VoiceService _servicioVoz = VoiceService();
  bool _estaEscuchando = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CuidadoViewModel>().saludarUsuario();
    });
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<CuidadoViewModel>();
    final hoy = DateTime.now();
    final bool ac = viewModel.altoContraste;
    
    final recordatoriosPendientes = viewModel.recordatoriosDeHoy.where((r) => r.estado == EstadoRecordatorio.pendiente).toList();
    final proximo = recordatoriosPendientes.isEmpty ? null : recordatoriosPendientes.first;

    return Scaffold(
      backgroundColor: ac ? Colors.black : Colors.white,
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          _construirCabeceraPremium(ac),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              children: [
                const SizedBox(height: 24),
                _construirBotonSOSPremium(context, ac),
                const SizedBox(height: 32),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 600),
              transitionBuilder: (Widget child, Animation<double> animation) {
                return SizeTransition(sizeFactor: animation, axis: Axis.vertical, child: FadeTransition(opacity: animation, child: child));
              },
              child: viewModel.bienestarRespondidoSesion 
                ? const SizedBox.shrink() 
                : Column(
                    children: [
                      _construirPreguntaBienestarPremium(viewModel, ac),
                      const SizedBox(height: 32),
                    ],
                  ),
            ),
            _construirSeccionFecha(hoy, ac),
            const SizedBox(height: 24),
            if (proximo != null) 
              _construirTarjetaProximoPremium(context, proximo, ac)
            else 
              _construirTarjetaVaciaPremium(context, ac),
            const SizedBox(height: 32),
            Text('Centro de Control', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: ac ? Colors.white : Colors.black87)),
            const SizedBox(height: 16),
            _construirAccionVozPremium(context, ac),
            const SizedBox(height: 16),
            _construirFilaBotonesPremium(context, proximo, ac),
            const SizedBox(height: 16),
                _construirBarraHidratacionPremium(viewModel, ac),
                const SizedBox(height: 40),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _construirSeccionFecha(DateTime hoy, bool ac) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.calendar_today_rounded, size: 16, color: ac ? Colors.yellow : Colors.blue.shade400),
            const SizedBox(width: 8),
            Text(
              DateFormat('EEEE, d', 'es_ES').format(hoy).toUpperCase(),
              style: TextStyle(color: ac ? Colors.yellow : Colors.blue.shade400, fontWeight: FontWeight.bold, letterSpacing: 1.5, fontSize: 13),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          DateFormat('MMMM yyyy', 'es_ES').format(hoy).toUpperCase(),
          style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: ac ? Colors.white : Colors.black, height: 1.1),
        ),
      ],
    );
  }

  Widget _construirCabeceraPremium(bool ac) {
    final user = FirebaseAuth.instance.currentUser;
    final nombre = user?.displayName?.split(' ').first ?? 'Usuario';
    final hora = DateTime.now().hour;
    String saludo = hora < 12 ? 'Buenos días' : (hora < 20 ? 'Buenas tardes' : 'Buenas noches');

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(28, 40, 28, 30),
      decoration: BoxDecoration(
        gradient: ac ? null : LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.blue.shade800,
            Colors.blue.shade600,
            Colors.cyan.shade400,
          ],
        ),
        color: ac ? Colors.grey.shade900 : null,
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(40),
          bottomRight: Radius.circular(40),
        ),
        boxShadow: ac ? [] : [
          BoxShadow(
            color: Colors.blue.withOpacity(0.25),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        children: [
          _construirAvatarPremium(user, ac),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  saludo, 
                  style: TextStyle(
                    color: ac ? Colors.white70 : Colors.white.withOpacity(0.9), 
                    fontSize: 15, 
                    fontWeight: FontWeight.w500,
                    letterSpacing: 0.8,
                  )
                ),
                Text(
                  nombre, 
                  style: const TextStyle(
                    color: Colors.white, 
                    fontSize: 32, 
                    fontWeight: FontWeight.w900, 
                    letterSpacing: -0.5
                  ), 
                  overflow: TextOverflow.ellipsis
                ),
              ],
            ),
          ),
          Container(
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(15),
            ),
            child: IconButton(
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const SettingsScreen())),
              icon: const Icon(Icons.settings_suggest_rounded, color: Colors.white, size: 26),
            ),
          )
        ],
      ),
    );
  }

  Widget _construirAvatarPremium(User? user, bool ac) {
    return InkWell(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const SettingsScreen())),
      borderRadius: BorderRadius.circular(30),
      child: Container(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          boxShadow: ac ? [] : [BoxShadow(color: Colors.black12, blurRadius: 10, offset: const Offset(0, 4))],
          border: Border.all(color: Colors.white.withOpacity(0.5), width: 2),
        ),
        child: CircleAvatar(
          key: ValueKey(user?.photoURL),
          radius: 28,
          backgroundColor: ac ? Colors.grey.shade900 : Colors.blue.shade50,
          backgroundImage: user?.photoURL != null ? NetworkImage(user!.photoURL!) : null,
          child: user?.photoURL == null ? Icon(Icons.person_rounded, color: ac ? Colors.white54 : Colors.blue.shade300, size: 30) : null,
        ),
      ),
    );
  }

  Widget _construirBotonSOSPremium(BuildContext context, bool ac) {
    return GestureDetector(
      onLongPress: () => _lanzarSOS(context),
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          gradient: ac ? null : LinearGradient(colors: [Colors.red.shade600, Colors.red.shade800], begin: Alignment.topLeft, end: Alignment.bottomRight),
          color: ac ? Colors.red : null,
          borderRadius: BorderRadius.circular(28),
          boxShadow: ac ? [] : [BoxShadow(color: Colors.red.withOpacity(0.4), blurRadius: 20, offset: const Offset(0, 10))],
          border: ac ? Border.all(color: Colors.white, width: 3) : null,
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), shape: BoxShape.circle),
              child: const Icon(Icons.health_and_safety_rounded, color: Colors.white, size: 36),
            ),
            const SizedBox(width: 20),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('ASISTENCIA SOS', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 18, letterSpacing: 1.2)),
                  Text('Mantén pulsado para pedir ayuda', style: TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.w500)),
                ],
              ),
            ),
            Icon(Icons.touch_app_rounded, color: Colors.white.withOpacity(0.7), size: 28),
          ],
        ),
      ),
    );
  }


  Widget _construirTarjetaProximoPremium(BuildContext context, Recordatorio r, bool ac) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: ac ? Colors.black : (r.estaVencido ? Colors.red.shade50 : Colors.white),
        borderRadius: BorderRadius.circular(32),
        border: Border.all(
          color: ac 
            ? (r.estaVencido ? Colors.red : Colors.yellow) 
            : (r.estaVencido ? Colors.red.shade300 : Colors.blue.shade100), 
          width: ac ? 3 : 1.5
        ),
        boxShadow: ac ? [] : [BoxShadow(color: (r.estaVencido ? Colors.red : Colors.blue).withOpacity(0.08), blurRadius: 25, offset: const Offset(0, 10))],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            decoration: BoxDecoration(
              color: ac 
                ? (r.estaVencido ? Colors.red.withOpacity(0.3) : Colors.grey.shade900) 
                : (r.estaVencido ? Colors.red.shade100 : Colors.blue.shade50.withOpacity(0.5)),
              borderRadius: const BorderRadius.only(topLeft: Radius.circular(30), topRight: Radius.circular(30)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(Icons.access_time_rounded, size: 18, color: ac ? (r.estaVencido ? Colors.redAccent : Colors.yellow) : (r.estaVencido ? Colors.red : Colors.blue.shade700)),
                    const SizedBox(width: 10),
                    Text(r.estaVencido ? 'TOMA VENCIDA' : 'SIGUIENTE TOMA', style: TextStyle(color: ac ? (r.estaVencido ? Colors.redAccent : Colors.white) : (r.estaVencido ? Colors.red : Colors.blue.shade700), fontWeight: FontWeight.w900, fontSize: 12, letterSpacing: 1.1)),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(color: ac ? (r.estaVencido ? Colors.red : Colors.yellow) : (r.estaVencido ? Colors.red : Colors.blue), borderRadius: BorderRadius.circular(8)),
                  child: Text(r.hora.format(context), style: TextStyle(color: ac ? (r.estaVencido ? Colors.white : Colors.black) : Colors.white, fontWeight: FontWeight.bold, fontSize: 14)),
                )
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(24),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(color: ac ? Colors.grey.shade900 : (r.estaVencido ? Colors.red.shade100 : Colors.blue.shade50), borderRadius: BorderRadius.circular(20)),
                  child: Icon(Icons.medication_rounded, color: ac ? (r.estaVencido ? Colors.redAccent : Colors.yellow) : (r.estaVencido ? Colors.red : Colors.blue), size: 40),
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(r.titulo, style: TextStyle(color: ac ? Colors.white : Colors.black, fontSize: 22, fontWeight: FontWeight.bold, height: 1.1)),
                      const SizedBox(height: 4),
                      Text(r.descripcion, style: TextStyle(color: ac ? Colors.white70 : Colors.grey.shade600, fontSize: 15, fontWeight: FontWeight.w500)),
                    ],
                  ),
                ),
                IconButton.filled(
                  onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => ReminderDetailScreen(recordatorio: r))),
                  icon: const Icon(Icons.arrow_forward_rounded),
                  style: IconButton.styleFrom(backgroundColor: ac ? Colors.yellow : Colors.blue, foregroundColor: ac ? Colors.black : Colors.white),
                )
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _construirTarjetaVaciaPremium(BuildContext context, bool ac) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: ac ? Colors.black : Colors.white,
        borderRadius: BorderRadius.circular(32),
        border: Border.all(color: ac ? Colors.white : Colors.grey.shade100, width: 2),
        boxShadow: ac ? [] : [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 20)],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(color: ac ? Colors.green.withOpacity(0.2) : Colors.green.shade50, shape: BoxShape.circle),
            child: Icon(Icons.assignment_turned_in_rounded, size: 50, color: ac ? Colors.greenAccent : Colors.green.shade400),
          ),
          const SizedBox(height: 24),
          Text('¡Día al corriente!', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: ac ? Colors.white : Colors.black87)),
          const SizedBox(height: 8),
          Text('No tienes medicamentos pendientes por ahora.', style: TextStyle(color: ac ? Colors.white70 : Colors.grey.shade500, fontSize: 16, fontWeight: FontWeight.w500), textAlign: TextAlign.center),
          const SizedBox(height: 32),
          ElevatedButton.icon(
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const AddReminderScreen())),
            icon: const Icon(Icons.add_rounded, size: 24),
            label: const Text('AÑADIR RECORDATORIO'),
            style: ElevatedButton.styleFrom(
              backgroundColor: ac ? Colors.white : Colors.blue.shade600,
              foregroundColor: ac ? Colors.black : Colors.white,
              elevation: 4,
              shadowColor: Colors.blue.withOpacity(0.3),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
            ),
          ),
        ],
      ),
    );
  }



  Widget _construirPreguntaBienestarPremium(CuidadoViewModel viewModel, bool ac) {
    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: ac ? Colors.black : Colors.orange.shade50.withOpacity(0.3),
        borderRadius: BorderRadius.circular(35),
        border: Border.all(color: ac ? Colors.orange : Colors.orange.shade100, width: 2),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(color: Colors.orange.withOpacity(0.1), borderRadius: BorderRadius.circular(20)),
            child: const Text('BIENESTAR', style: TextStyle(color: Colors.orange, fontWeight: FontWeight.w900, fontSize: 11, letterSpacing: 1.2)),
          ),
          const SizedBox(height: 16),
          Text('¿Cómo te sientes en este momento?', textAlign: TextAlign.center, style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: ac ? Colors.white : Colors.black87, height: 1.1)),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _botonBienestarPremium(Icons.sentiment_very_dissatisfied_rounded, 'MAL', Colors.red, () => viewModel.registrarBienestar(0), ac),
              _botonBienestarPremium(Icons.sentiment_neutral_rounded, 'BIEN', Colors.orange, () => viewModel.registrarBienestar(1), ac),
              _botonBienestarPremium(Icons.sentiment_very_satisfied_rounded, 'GENIAL', Colors.green, () => viewModel.registrarBienestar(2), ac),
            ],
          ),
        ],
      ),
    );
  }

  Widget _botonBienestarPremium(IconData icon, String label, Color color, VoidCallback onTap, bool ac) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(color: ac ? Colors.white12 : Colors.white, borderRadius: BorderRadius.circular(20), boxShadow: ac ? [] : [BoxShadow(color: color.withOpacity(0.1), blurRadius: 10)]),
        child: Column(
          children: [
            Icon(icon, color: color, size: 38),
            const SizedBox(height: 8),
            Text(label, style: TextStyle(color: color, fontWeight: FontWeight.w900, fontSize: 11)),
          ],
        ),
      ),
    );
  }

  Widget _construirAccionVozPremium(BuildContext context, bool ac) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: ac ? null : LinearGradient(colors: [Colors.blue.shade600, Colors.blue.shade800]),
        color: ac ? Colors.blue.shade900 : null,
        borderRadius: BorderRadius.circular(30),
        boxShadow: ac ? [] : [BoxShadow(color: Colors.blue.withOpacity(0.3), blurRadius: 20, offset: const Offset(0, 10))],
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: _alternarEscuchaPremium,
            child: Stack(
              alignment: Alignment.center,
              children: [
                if (_estaEscuchando)
                   const SizedBox(height: 60, width: 60, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: const BoxDecoration(color: Colors.white24, shape: BoxShape.circle),
                  child: Icon(_estaEscuchando ? Icons.mic_rounded : Icons.mic_none_rounded, color: Colors.white, size: 28),
                ),
              ],
            ),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(_estaEscuchando ? 'TE ESCUCHO...' : '¿NECESITAS ALGO?', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 18)),
                Text(_estaEscuchando ? 'Habla ahora...' : 'Dime "Tomar medicina"', style: const TextStyle(color: Colors.white70, fontSize: 13)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _alternarEscuchaPremium() {
    setState(() => _estaEscuchando = true);
    final viewModel = context.read<CuidadoViewModel>();
    
    _servicioVoz.listen(onResult: (texto) {
      if (mounted) {
        setState(() => _estaEscuchando = false);
        if (texto.isNotEmpty) {
          viewModel.procesarComandoVoz(texto, context);
        }
      }
    });
  }

  Widget _construirFilaBotonesPremium(BuildContext context, Recordatorio? proximo, bool ac) {
    return Row(
      children: [
        _construirBotonAccionPremium(
          'MIS MEDICINAS', 
          'Ver lista completa', 
          Icons.medication_liquid_rounded, 
          Colors.indigo, 
          () => Navigator.push(context, MaterialPageRoute(builder: (context) => const ReminderListScreen())),
          ac
        ),
        const SizedBox(width: 16),
        _construirBotonAccionPremium(
          'CONTACTAR', 
          'Red de apoyo', 
          Icons.quick_contacts_dialer_rounded, 
          Colors.teal, 
          () => Navigator.push(context, MaterialPageRoute(builder: (context) => const ContactsScreen())),
          ac
        ),
      ],
    );
  }

  Widget _construirBotonAccionPremium(String title, String sub, IconData icon, Color color, VoidCallback onTap, bool ac) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(28),
        child: Container(
          padding: const EdgeInsets.all(20),
          height: 120,
          decoration: BoxDecoration(
            color: ac ? Colors.black : Colors.white,
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: ac ? color : Colors.grey.shade100, width: 2),
            boxShadow: ac ? [] : [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 15, offset: const Offset(0, 5))],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(icon, color: color, size: 32),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: TextStyle(fontWeight: FontWeight.w900, fontSize: 14, color: ac ? Colors.white : Colors.black87)),
                  Text(sub, style: TextStyle(fontSize: 10, color: ac ? Colors.white70 : Colors.grey.shade600, fontWeight: FontWeight.bold)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _construirBarraHidratacionPremium(CuidadoViewModel viewModel, bool ac) {
    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: ac ? Colors.black : Colors.white,
        borderRadius: BorderRadius.circular(32),
        border: Border.all(color: ac ? Colors.cyan : Colors.blue.shade100, width: 2),
        boxShadow: ac ? [] : [BoxShadow(color: Colors.blue.withOpacity(0.06), blurRadius: 30, offset: const Offset(0, 10))],
      ),
      child: Column(
        children: [
          Row(
             mainAxisAlignment: MainAxisAlignment.spaceBetween,
             children: [
               Row(children: [
                 Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: Colors.blue.withOpacity(0.1), shape: BoxShape.circle), child: Icon(Icons.opacity_rounded, color: ac ? Colors.cyan : Colors.blue, size: 28)),
                 const SizedBox(width: 14),
                 Text('HIDRATACIÓN', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 17, color: ac ? Colors.white : Colors.blue.shade800, letterSpacing: 1.0)),
               ]),
               Text('${viewModel.vasosAgua} / 8', style: TextStyle(fontWeight: FontWeight.w900, color: ac ? Colors.cyan : Colors.blue, fontSize: 22)),
             ]
          ),
          const SizedBox(height: 24),
          Stack(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(15),
                child: LinearProgressIndicator(
                  value: viewModel.vasosAgua / 8,
                  backgroundColor: ac ? Colors.grey.shade900 : Colors.blue.shade50,
                  color: ac ? Colors.cyan : Colors.blue,
                  minHeight: 20,
                ),
              ),
              if (viewModel.vasosAgua > 0)
                const Positioned.fill(child: Center(child: Text('🥛 ¡Casi lo logras!', style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)))),
            ],
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () => viewModel.registrarAgua(),
            style: ElevatedButton.styleFrom(
              backgroundColor: ac ? Colors.cyan : Colors.blue.shade600,
              foregroundColor: ac ? Colors.black : Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
              padding: const EdgeInsets.symmetric(vertical: 18),
            ),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.add_circle_outline_rounded),
                SizedBox(width: 12),
                Text('BEBER 1 VASO DE AGUA', style: TextStyle(fontWeight: FontWeight.w900)),
              ],
            ),
          )
        ],
      )
    );
  }
  void _lanzarSOS(BuildContext context) async {
    final viewModel = context.read<CuidadoViewModel>();
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('¿Necesitas ayuda urgente?', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.red)),
        content: const Text('Se enviará tu ubicación GPS a tus contactos de emergencia ahora mismo.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('CANCELAR')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () {
              Navigator.pop(context);
              viewModel.lanzarSOS();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('🔴 ALERTA SOS ENVIADA CON TU UBICACIÓN'), backgroundColor: Colors.red),
              );
            },
            child: const Text('SÍ, ENVIAR SOS', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}
