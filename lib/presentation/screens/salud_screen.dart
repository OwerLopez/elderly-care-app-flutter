import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/app_theme.dart';
import '../../core/weather_service.dart';
import '../../data/models/signo_vital.dart';
import '../viewmodels/reminder_view_model.dart';
import 'graficos_salud_screen.dart';
import 'sopa_letras_screen.dart';

class SaludScreen extends StatefulWidget {
  const SaludScreen({super.key});

  @override
  State<SaludScreen> createState() => _SaludScreenState();
}

class _SaludScreenState extends State<SaludScreen> {
  final _weatherService = WeatherService();
  Map<String, dynamic>? _clima;
  bool _cargandoClima = false;
  
  // Nivel de actividad simple (Simulado o guardado en ViewModel idealmente, aquí local por simplicidad del demo)
  int _nivelActividad = 1; // 0: Sedentario, 1: Moderado, 2: Activo

  @override
  void initState() {
    super.initState();
    _cargarClima();
  }

  Future<void> _cargarClima() async {
    setState(() => _cargandoClima = true);
    try {
      final data = await _weatherService.fetchWeather();
      if (mounted) setState(() { _clima = data; _cargandoClima = false; });
    } catch (e) {
      if (mounted) setState(() { _clima = null; _cargandoClima = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<CuidadoViewModel>();
    final ac = viewModel.altoContraste;

    return Scaffold(
      backgroundColor: ac ? Colors.black : Colors.grey.shade50,
      appBar: AppBar(
        title: Text('Mi Salud y Bienestar', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 24, color: ac ? Colors.white : Colors.black)),
        backgroundColor: ac ? Colors.black : Colors.white,
        elevation: 0,
        centerTitle: true,
        iconTheme: IconThemeData(color: ac ? Colors.white : Colors.black),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        physics: const BouncingScrollPhysics(),
        child: Column(
          children: [
             _cargandoClima 
                ? _construirCargandoClima(ac)
                : (_clima != null ? _construirTarjetaClima(ac) : _construirErrorClima(ac)),
             const SizedBox(height: 24),
             _construirTarjetaVitalidadPremium(viewModel, ac),
             const SizedBox(height: 32),
             _construirSeccionGimnasioMental(ac),
             const SizedBox(height: 32),
             _construirSeccionLogros(viewModel, ac),
             const SizedBox(height: 32),
             _construirSeccionConsejosAI(viewModel, ac),
             const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _construirCabeceraSeccion(String titulo, IconData icono, bool ac) {
    return Row(
      children: [
        Icon(icono, color: ac ? Colors.yellow : Colors.blue.shade700, size: 28),
        const SizedBox(width: 12),
        Text(titulo, style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: ac ? Colors.white : Colors.black87)),
      ],
    );
  }

  Widget _construirTarjetaVitalidadPremium(CuidadoViewModel vm, bool ac) {
    double nivel = vm.hidratacionActual;
    Color colorNivel = nivel < 0.3 ? Colors.orange : (nivel < 0.7 ? Colors.blue : Colors.green);
    if (ac) colorNivel = nivel < 0.3 ? Colors.yellow : Colors.cyan;
    
    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: ac ? Colors.black : Colors.white,
        borderRadius: BorderRadius.circular(35),
        border: Border.all(color: ac ? colorNivel.withOpacity(0.5) : Colors.blue.shade50, width: 2),
        boxShadow: ac ? [] : [
          BoxShadow(color: colorNivel.withOpacity(0.1), blurRadius: 30, offset: const Offset(0, 15)),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                      decoration: BoxDecoration(color: colorNivel.withOpacity(0.1), borderRadius: BorderRadius.circular(20)),
                      child: Text("TU VITALIDAD", style: TextStyle(color: colorNivel, fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 1.2)),
                    ),
                    const SizedBox(height: 12),
                    Text(nivel > 0.7 ? "¡Excelente!" : (nivel > 0.3 ? "Todo Bien" : "Toma un descanso"), 
                      style: TextStyle(fontSize: 30, fontWeight: FontWeight.w900, color: ac ? Colors.white : Colors.black87, height: 1.0)),
                    const SizedBox(height: 4),
                    Text("Sigue así, vas por buen camino.", style: TextStyle(color: ac ? Colors.white70 : Colors.grey.shade500, fontSize: 13)),
                  ],
                ),
              ),
              const SizedBox(width: 20),
              Stack(
                alignment: Alignment.center,
                children: [
                   Container(
                     height: 100, width: 100,
                     decoration: BoxDecoration(
                       shape: BoxShape.circle,
                       boxShadow: ac ? [] : [BoxShadow(color: colorNivel.withOpacity(0.2), blurRadius: 20)],
                     ),
                     child: CircularProgressIndicator(
                       value: nivel <= 0 ? 0.05 : (nivel > 1.0 ? 1.0 : nivel),
                       strokeWidth: 10,
                       backgroundColor: ac ? Colors.grey.shade900 : Colors.grey.shade100,
                       color: colorNivel,
                       strokeCap: StrokeCap.round,
                     ),
                   ),
                   Icon(Icons.monitor_heart_rounded, color: colorNivel, size: 38),
                ],
              )
            ],
          ),
          const SizedBox(height: 32),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(color: ac ? Colors.grey.shade900 : Colors.grey.shade50, borderRadius: BorderRadius.circular(25)),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Expanded(child: _itemMiniStatusPremium("Agua", "${vm.vasosAgua}/8", Icons.water_drop_rounded, Colors.blue, ac)),
                Container(height: 30, width: 1, color: ac ? Colors.white12 : Colors.grey.shade200),
                Expanded(child: _itemMiniStatusPremium("Ánimo", vm.bienestarHoy == 2 ? "Genial" : (vm.bienestarHoy == 1 ? "Bien" : "Mal"), Icons.face_retouching_natural_rounded, Colors.orange, ac)),
                Container(height: 30, width: 1, color: ac ? Colors.white12 : Colors.grey.shade200),
                Expanded(child: _itemMiniStatusPremium("Salud", vm.signosVitales.isEmpty ? "Pendiente" : "Controlado", Icons.favorite_rounded, Colors.red, ac)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _itemMiniStatusPremium(String label, String value, IconData icon, Color color, bool ac) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: color, size: 24),
        const SizedBox(height: 8),
        Text(value, textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16, color: ac ? Colors.white : Colors.black87)),
        Text(label, textAlign: TextAlign.center, style: TextStyle(fontSize: 10, color: ac ? Colors.white54 : Colors.grey.shade600, fontWeight: FontWeight.bold, letterSpacing: 0.5)),
      ],
    );
  }

  Widget _construirSeccionGimnasioMental(bool ac) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _construirCabeceraSeccion("Gimnasio Mental", Icons.psychology_rounded, ac),
        const SizedBox(height: 16),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            gradient: ac ? null : LinearGradient(colors: [Colors.purple.shade400, Colors.purple.shade700]),
            color: ac ? Colors.black : null,
            borderRadius: BorderRadius.circular(30),
            border: ac ? Border.all(color: Colors.purpleAccent, width: 2) : null,
            boxShadow: ac ? [] : [BoxShadow(color: Colors.purple.withOpacity(0.3), blurRadius: 20, offset: const Offset(0, 10))],
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text("DESAFÍO DEL DÍA", style: TextStyle(color: Colors.white70, fontWeight: FontWeight.bold, fontSize: 11, letterSpacing: 1.2)),
                    const SizedBox(height: 8),
                    const Text("Sopa de Letras", style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    const Text("Mantén tu mente activa y joven con este juego rápido.", style: TextStyle(color: Colors.white70, fontSize: 13)),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () {
                        Navigator.push(context, MaterialPageRoute(builder: (context) => const SopaLetrasScreen()));
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: Colors.purple,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                      ),
                      child: const Text("¡EMPEZAR!", style: TextStyle(fontWeight: FontWeight.bold)),
                    )
                  ],
                ),
              ),
              const Icon(Icons.extension_rounded, color: Colors.white24, size: 80),
            ],
          ),
        ),
      ],
    );
  }

  Widget _construirSeccionLogros(CuidadoViewModel vm, bool ac) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _construirCabeceraSeccion("Tus Logros de Hoy", Icons.emoji_events_rounded, ac),
        const SizedBox(height: 16),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _tarjetaLogro("Súper Hidratado", "${vm.vasosAgua}/8", Icons.water_drop_rounded, Colors.blue, vm.vasosAgua >= 4, ac),
              const SizedBox(width: 16),
              _tarjetaLogro("Mente Sana", "1/1", Icons.auto_awesome_rounded, Colors.teal, true, ac),
              const SizedBox(width: 16),
              _tarjetaLogro("Corazón Fuerte", vm.signosVitales.length.toString(), Icons.favorite_rounded, Colors.red, vm.signosVitales.isNotEmpty, ac),
            ],
          ),
        ),
      ],
    );
  }

  Widget _tarjetaLogro(String titulo, String progreso, IconData icono, Color color, bool completado, bool ac) {
    return Container(
      width: 140,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: ac ? Colors.grey.shade900 : Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: completado ? (ac ? color : color.withOpacity(0.3)) : (ac ? Colors.white12 : Colors.grey.shade100), width: 2),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: completado ? color.withOpacity(0.1) : Colors.grey.shade50, shape: BoxShape.circle),
            child: Icon(icono, color: completado ? color : Colors.grey.shade300, size: 30),
          ),
          const SizedBox(height: 12),
          Text(titulo, textAlign: TextAlign.center, style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: ac ? Colors.white : Colors.black87)),
          const SizedBox(height: 4),
          Text(progreso, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w900, color: color)),
        ],
      ),
    );
  }

  Widget _construirSeccionConsejosAI(CuidadoViewModel vm, bool ac) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: ac ? Colors.black : Colors.teal.shade50,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: ac ? Colors.tealAccent : Colors.teal.shade100, width: 2),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Icon(Icons.auto_awesome_rounded, color: ac ? Colors.tealAccent : Colors.teal),
              const SizedBox(width: 12),
              Text("CONSEJO DE DR. IA", style: TextStyle(fontWeight: FontWeight.w900, color: ac ? Colors.tealAccent : Colors.teal.shade700, letterSpacing: 1.2)),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            "\"${vm.obtenerConsejoIA()}\"",
            style: TextStyle(fontSize: 16, color: ac ? Colors.white : Colors.teal.shade900, height: 1.5, fontStyle: FontStyle.italic),
          ),
        ],
      ),
    );
  }
  Widget _construirTarjetaClima(bool ac) {
    if (_clima == null) return _construirErrorClima(ac);
    final temp = _clima!['main']['temp'].toDouble();
    final desc = _clima!['weather'][0]['description'];
    final recomendacion = _weatherService.getWeatherAlert(temp);
    
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: ac ? Colors.black : Colors.blue.shade50,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: ac ? Colors.cyan : Colors.blue.shade100, width: 2),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: ac ? Colors.grey.shade800 : Colors.white, shape: BoxShape.circle),
            child: Icon(_getClimaIcon(desc), color: ac ? Colors.yellow : Colors.orange, size: 36),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      (_clima!['name'] ?? 'Ubicación').toString().toUpperCase(), 
                      style: TextStyle(fontWeight: FontWeight.bold, color: ac ? Colors.cyan : Colors.blue.shade300, fontSize: 11, letterSpacing: 1.2)
                    ),
                    InkWell(onTap: _cargarClima, child: Icon(Icons.refresh, size: 16, color: ac ? Colors.white54 : Colors.blue.shade200)),
                  ],
                ),
                Text('${temp.toStringAsFixed(1)}°C', style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: ac ? Colors.white : Colors.blue.shade800)),
                Text(desc.toUpperCase(), style: TextStyle(fontWeight: FontWeight.w500, color: ac ? Colors.white70 : Colors.blue.shade400, fontSize: 13)),
                const SizedBox(height: 4),
                Text("Dato IA: $recomendacion", style: TextStyle(color: ac ? Colors.yellowAccent : Colors.blue.shade700, fontWeight: FontWeight.bold, fontSize: 12)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _construirErrorClima(bool ac) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(color: ac ? Colors.black : Colors.red.shade50, borderRadius: BorderRadius.circular(24), border: Border.all(color: Colors.red.shade100)),
        child: Row(
          children: [
            Icon(Icons.cloud_off_rounded, color: Colors.red.shade400, size: 30),
            const SizedBox(width: 16),
            Expanded(child: Text('Sin conexión al clima.', style: TextStyle(color: ac ? Colors.red : Colors.red.shade700, fontWeight: FontWeight.bold))),
            IconButton(onPressed: _cargarClima, icon: const Icon(Icons.refresh, color: Colors.red)),
          ],
        ),
      );
  }

  Widget _construirCargandoClima(bool ac) {
    return Center(child: CircularProgressIndicator(color: ac ? Colors.white : Colors.blue));
  }

  IconData _getClimaIcon(String desc) {
    desc = desc.toLowerCase();
    if (desc.contains('nube') || desc.contains('cloud')) return Icons.cloud_rounded;
    if (desc.contains('lluvia') || desc.contains('rain')) return Icons.umbrella_rounded;
    if (desc.contains('tormenta') || desc.contains('storm')) return Icons.thunderstorm_rounded;
    if (desc.contains('nieve') || desc.contains('snow')) return Icons.ac_unit_rounded;
    return Icons.wb_sunny_rounded;
  }
}
