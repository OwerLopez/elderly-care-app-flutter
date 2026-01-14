import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';
import '../../core/app_theme.dart';
import '../../core/ui_utils.dart';
import '../viewmodels/reminder_view_model.dart';
import '../../data/models/reminder.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  bool _mostrarCalendario = true;
  DateTime _diaSeleccionado = DateTime.now();

  void _compartirReporte(CuidadoViewModel viewModel) {
     final recordatoriosDia = viewModel.recordatorios.where((r) => 
      r.fecha.year == _diaSeleccionado.year && 
      r.fecha.month == _diaSeleccionado.month && 
      r.fecha.day == _diaSeleccionado.day
    ).toList();
    
    // ... (Logica de reporte existente simplificada o encapsulada)
    // Por brevedad del cambio UI, asumimos la logica existente o la invocamos si estuviera externa.
    // Replicamos la logica de compartir brevemente:
    
    final sb = StringBuffer();
    sb.writeln('📋 REPORTE DE CUIDADO MAYOR');
    sb.writeln('📅 ${DateFormat('d MMMM yyyy', 'es_ES').format(_diaSeleccionado)}');
    sb.writeln('--------------------------------');

     if (recordatoriosDia.isEmpty) {
      sb.writeln('Sin actividad registrada.');
    } else {
      for (var r in recordatoriosDia) {
        String estadoStr = r.estado == EstadoRecordatorio.confirmado ? '✅' : (r.estado == EstadoRecordatorio.pospuesto ? '⏰' : '⏳');
        sb.writeln('$estadoStr ${r.hora.format(context)} - ${r.titulo}');
      }
    }
    
    Share.share(sb.toString());
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<CuidadoViewModel>();
    final ac = viewModel.altoContraste;
    
    final recordatoriosDia = viewModel.recordatorios.where((r) => 
      r.fecha.year == _diaSeleccionado.year && 
      r.fecha.month == _diaSeleccionado.month && 
      r.fecha.day == _diaSeleccionado.day
    ).toList();

    int completados = viewModel.recordatorios.where((r) => r.estado == EstadoRecordatorio.confirmado).length;
    int total = viewModel.recordatorios.length;
    double cumplimiento = total > 0 ? (completados / total) : 0.0;

    return Scaffold(
      backgroundColor: ac ? Colors.black : Colors.grey.shade50,
      appBar: AppBar(
        title: Text('Historial', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 24, color: ac ? Colors.white : Colors.black)),
        centerTitle: true,
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            onPressed: () => _compartirReporte(viewModel),
            icon: Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: ac ? Colors.white24 : Colors.blue.withOpacity(0.1), shape: BoxShape.circle), child: Icon(Icons.ios_share_rounded, color: ac ? Colors.white : Colors.blue, size: 20)),
            tooltip: 'Compartir',
          )
        ],
        elevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: ac ? Colors.white : Colors.black,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          physics: const BouncingScrollPhysics(),
          children: [
            const SizedBox(height: 12),
            _construirTarjetaCumplimientoPremium(cumplimiento, ac),
            const SizedBox(height: 24),
            _construirSelectorVista(ac),
            const SizedBox(height: 24),
            _construirCalendarioMini(ac),
            const SizedBox(height: 32),
            Text(
              'Hoy, ${DateFormat('d \'de\' MMMM', 'es_ES').format(_diaSeleccionado)}',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: ac ? Colors.white : Colors.black),
            ),
            const SizedBox(height: 20),
            if (recordatoriosDia.isEmpty)
              _construirEstadoVacio(ac)
            else
              ...recordatoriosDia.map((r) => _construirItemHistorialPremium(r, ac, context)),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _construirTarjetaCumplimientoPremium(double valor, bool ac) {
    final porcentaje = (valor * 100).toInt();
    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        gradient: ac ? null : LinearGradient(colors: [Colors.blue.shade700, Colors.blue.shade900]),
        color: ac ? Colors.black : null,
        borderRadius: BorderRadius.circular(30),
        border: ac ? Border.all(color: Colors.blueAccent, width: 2) : null,
        boxShadow: ac ? [] : [BoxShadow(color: Colors.blue.withOpacity(0.3), blurRadius: 20, offset: const Offset(0, 10))],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Tu Nivel de Éxito', style: TextStyle(color: Colors.white70, fontWeight: FontWeight.bold, fontSize: 13, letterSpacing: 1.0)),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Text('$porcentaje%', style: TextStyle(fontSize: 40, fontWeight: FontWeight.w900, color: Colors.white, height: 1.0)),
                    const SizedBox(width: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(8)),
                      child: const Text('¡MUY BIEN!', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 10)),
                    )
                  ],
                ),
                const SizedBox(height: 20),
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: LinearProgressIndicator(
                    value: valor,
                    minHeight: 10,
                    backgroundColor: Colors.white12,
                    color: Colors.white,
                  ),
                )
              ],
            ),
          ),
          const SizedBox(width: 24),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(color: Colors.white12, shape: BoxShape.circle),
            child: const Icon(Icons.auto_graph_rounded, color: Colors.white, size: 36),
          ),
        ],
      ),
    );
  }

  Widget _construirSelectorVista(bool ac) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: ac ? Colors.grey.shade900 : Colors.grey.shade100,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Expanded(
            child: _botonSelector('Calendario', Icons.calendar_today_rounded, _mostrarCalendario, ac, () => setState(() => _mostrarCalendario = true)),
          ),
          Expanded(
            child: _botonSelector('Lista', Icons.list_rounded, !_mostrarCalendario, ac, () => setState(() => _mostrarCalendario = false)),
          ),
        ],
      ),
    );
  }

  Widget _botonSelector(String label, IconData icon, bool sel, bool ac, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: sel ? (ac ? Colors.yellow : Colors.white) : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          boxShadow: sel && !ac ? [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 5)] : [],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 16, color: sel ? (ac ? Colors.black : Colors.blue) : (ac ? Colors.white70 : Colors.grey)),
            const SizedBox(width: 4),
            Flexible(child: Text(label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: sel ? (ac ? Colors.black : Colors.black) : (ac ? Colors.white70 : Colors.grey)), overflow: TextOverflow.ellipsis)),
          ],
        ),
      ),
    );
  }

  Widget _construirCalendarioMini(bool ac) {
    if (!_mostrarCalendario) return const SizedBox.shrink();

    final primerDiaMes = DateTime(_diaSeleccionado.year, _diaSeleccionado.month, 1);
    final ultimoDiaMes = DateTime(_diaSeleccionado.year, _diaSeleccionado.month + 1, 0);
    final diasEnMes = ultimoDiaMes.day;
    final primerDiaSemana = primerDiaMes.weekday; // 1 = Lunes, 7 = Domingo

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: ac ? Colors.black : Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: ac ? Colors.white24 : Colors.grey.shade100, width: 2),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                onPressed: () => setState(() => _diaSeleccionado = DateTime(_diaSeleccionado.year, _diaSeleccionado.month - 1, 1)),
                icon: Icon(Icons.chevron_left_rounded, color: ac ? Colors.white : Colors.grey),
              ),
              Text(
                DateFormat('MMMM yyyy', 'es_ES').format(_diaSeleccionado).toUpperCase(),
                style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16, letterSpacing: 1.0, color: ac ? Colors.white : Colors.black87),
              ),
              IconButton(
                onPressed: () => setState(() => _diaSeleccionado = DateTime(_diaSeleccionado.year, _diaSeleccionado.month + 1, 1)),
                icon: Icon(Icons.chevron_right_rounded, color: ac ? Colors.white : Colors.grey),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: ['D', 'L', 'M', 'X', 'J', 'V', 'S'].map((d) => 
              SizedBox(width: 32, child: Center(child: Text(d, style: TextStyle(color: ac ? Colors.grey : Colors.grey.shade400, fontWeight: FontWeight.bold, fontSize: 12))))
            ).toList(),
          ),
          const SizedBox(height: 12),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 7, mainAxisSpacing: 8, crossAxisSpacing: 8),
            itemCount: 42, // Al menos 6 filas de 7
            itemBuilder: (context, index) {
              // Ajuste para que el primer día del mes caiga en el día correcto (Domingo = 0 en el grid si usamos D-L-M...)
              // En Dart weekday 1=Lunes, 7=Domingo.
              // Queremos D=0, L=1, M=2, X=3, J=4, V=5, S=6.
              int offset = primerDiaMes.weekday % 7; 
              int diaNum = index - offset + 1;

              if (diaNum <= 0 || diaNum > diasEnMes) return const SizedBox.shrink();

              final diaActual = DateTime(_diaSeleccionado.year, _diaSeleccionado.month, diaNum);
              bool esSeleccionado = diaNum == _diaSeleccionado.day;
              bool esHoy = DateTime.now().day == diaNum && DateTime.now().month == _diaSeleccionado.month && DateTime.now().year == _diaSeleccionado.year;

              return GestureDetector(
                onTap: () => setState(() => _diaSeleccionado = diaActual),
                child: Container(
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: esSeleccionado ? (ac ? Colors.yellow : Colors.blue.shade500) : Colors.transparent,
                    shape: BoxShape.circle,
                    border: esHoy && !esSeleccionado ? Border.all(color: ac ? Colors.white : Colors.blue.shade200, width: 2) : null,
                    boxShadow: esSeleccionado && !ac ? [BoxShadow(color: Colors.blue.withOpacity(0.3), blurRadius: 8, offset: const Offset(0, 4))] : [],
                  ),
                  child: Text(
                    '$diaNum',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: esSeleccionado ? (ac ? Colors.black : Colors.white) : (esHoy ? (ac ? Colors.white : Colors.blue) : (ac ? Colors.white : Colors.black87)),
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
  


  Widget _construirEstadoVacio(bool ac) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 40),
        child: Column(
          children: [
            Icon(Icons.event_busy_rounded, size: 50, color: ac ? Colors.grey : Colors.grey.shade300),
            const SizedBox(height: 16),
            Text('Sin actividad', style: TextStyle(color: ac ? Colors.grey : Colors.grey.shade500, fontWeight: FontWeight.bold, fontSize: 16)),
          ],
        ),
      ),
    );
  }

  Widget _construirItemHistorialPremium(Recordatorio r, bool ac, BuildContext context) {
    bool completado = r.estado == EstadoRecordatorio.confirmado;
    bool omitido = r.estado == EstadoRecordatorio.omitido;
    bool pospuesto = r.estado == EstadoRecordatorio.pospuesto;

    Color colorGlobal = Colors.blue;
    String statusText = "CONFIRMADO";
    IconData statusIcon = Icons.check_circle_rounded;
    
    if (omitido) {
      colorGlobal = Colors.red;
      statusText = "OMITIDO";
      statusIcon = Icons.cancel_rounded;
    } else if (pospuesto) {
      colorGlobal = Colors.orange;
      statusText = "POSPUESTO";
      statusIcon = Icons.timer_rounded;
    } else if (!completado) {
       colorGlobal = Colors.grey;
       statusText = "PENDIENTE";
       statusIcon = Icons.help_outline_rounded;
    }

    // Identificar icono sugerido por palabras clave
    IconData mainIcon = Icons.medication_rounded;
    String tit = r.titulo.toLowerCase();
    if (tit.contains('agua') || tit.contains('beber') || tit.contains('vaso')) mainIcon = Icons.water_drop_rounded;
    if (tit.contains('caminar') || tit.contains('pasos') || tit.contains('ejercicio')) mainIcon = Icons.directions_run_rounded;
    if (tit.contains('comer') || tit.contains('cena') || tit.contains('desayuno')) mainIcon = Icons.restaurant_rounded;

    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Eje del timeline (Hora y línea)
            Column(
              children: [
                Text(
                  DateFormat('HH:mm').format(DateTime(2021,1,1, r.hora.hour, r.hora.minute)),
                  style: TextStyle(fontWeight: FontWeight.w900, color: ac ? Colors.white : Colors.black87, fontSize: 13),
                ),
                Text(
                  r.hora.period == DayPeriod.am ? 'AM' : 'PM',
                  style: TextStyle(color: Colors.grey.shade500, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 0.5),
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: Container(
                    width: 2,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [colorGlobal.withOpacity(0.5), Colors.grey.shade100],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(width: 20),
            // Contenido de la tarjeta
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: ac ? Colors.black : Colors.white,
                  borderRadius: BorderRadius.circular(28),
                  border: Border.all(color: ac ? colorGlobal : Colors.grey.shade100, width: 2),
                  boxShadow: ac ? [] : [
                    BoxShadow(color: colorGlobal.withOpacity(0.05), blurRadius: 15, offset: const Offset(0, 10))
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: colorGlobal.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(statusIcon, size: 14, color: colorGlobal),
                              const SizedBox(width: 6),
                              Text(
                                statusText, 
                                style: TextStyle(color: colorGlobal, fontWeight: FontWeight.w900, fontSize: 10, letterSpacing: 0.8)
                              ),
                            ],
                          ),
                        ),
                        Icon(mainIcon, color: ac ? Colors.white24 : Colors.grey.shade200, size: 28),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      r.titulo, 
                      style: TextStyle(fontWeight: FontWeight.w900, fontSize: 20, color: ac ? Colors.white : Colors.black87, height: 1.1)
                    ),
                    const SizedBox(height: 6),
                    Text(
                      r.descripcion.isEmpty ? 'Registro automático del sistema.' : r.descripcion,
                      style: TextStyle(color: ac ? Colors.white70 : Colors.grey.shade600, fontSize: 14, height: 1.4, fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
