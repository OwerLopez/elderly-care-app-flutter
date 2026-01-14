import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:provider/provider.dart';
import '../viewmodels/reminder_view_model.dart';
import '../../data/models/signo_vital.dart';
import '../../core/app_theme.dart';

class GraficosSaludScreen extends StatelessWidget {
  const GraficosSaludScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<CuidadoViewModel>();
    final ac = viewModel.altoContraste;

    return Scaffold(
      backgroundColor: ac ? Colors.black : Colors.white,
      appBar: AppBar(
        title: Text('Tendencias de Salud', style: TextStyle(fontWeight: FontWeight.bold, color: ac ? Colors.white : Colors.black)),
        elevation: 0,
        backgroundColor: Colors.transparent,
        leading: IconButton(icon: Icon(Icons.arrow_back_ios_new, color: ac ? Colors.white : Colors.black), onPressed: () => Navigator.pop(context)),
      ),
      body: Consumer<CuidadoViewModel>(
        builder: (context, viewModel, child) {
          final signos = viewModel.signosVitales;
          if (signos.isEmpty) {
            return Center(child: Text('No hay datos suficientes para graficar.', style: TextStyle(color: ac ? Colors.white70 : Colors.black54)));
          }

          final presion = signos.where((s) => s.tipo == 'Presión').toList();
          final oxigeno = signos.where((s) => s.tipo == 'Oxígeno').toList();
          final peso = signos.where((s) => s.tipo == 'Peso').toList();

          return ListView(
            padding: const EdgeInsets.all(24),
            children: [
              if (presion.isNotEmpty) _construirCardGrafico('Presión Arterial', presion, ac ? Colors.cyan : Colors.red, ac),
              const SizedBox(height: 24),
              if (oxigeno.isNotEmpty) _construirCardGrafico('Saturación de Oxígeno', oxigeno, ac ? Colors.yellow : Colors.orange, ac),
              const SizedBox(height: 24),
              if (peso.isNotEmpty) _construirCardGrafico('Evolución de Peso', peso, ac ? Colors.white : Colors.blue, ac),
            ],
          );
        },
      ),
    );
  }

  Widget _construirCardGrafico(String titulo, List<SignoVital> datos, Color color, bool ac) {
    // Tomar los últimos 7 registros y revertir para orden cronológico
    final ultimosDatos = datos.take(7).toList().reversed.toList();
    if (ultimosDatos.isEmpty) return const SizedBox.shrink();

    return Card(
      elevation: ac ? 0 : 4,
      color: ac ? Colors.grey.shade900 : Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24), side: ac ? BorderSide(color: color.withOpacity(0.5)) : BorderSide.none),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(titulo, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: ac ? Colors.white : Colors.black87)),
            const SizedBox(height: 24),
            SizedBox(
              height: 220,
              child: LineChart(
                LineChartData(
                  gridData: FlGridData(
                    show: true, 
                    drawVerticalLine: false,
                    getDrawingHorizontalLine: (_) => FlLine(color: ac ? Colors.white10 : Colors.grey.shade100, strokeWidth: 1),
                  ),
                  titlesData: FlTitlesData(
                    show: true,
                    rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 30,
                        interval: 1,
                        getTitlesWidget: (value, meta) {
                          final index = value.toInt();
                          if (index >= 0 && index < ultimosDatos.length) {
                             final fecha = ultimosDatos[index].fecha;
                             return Padding(
                               padding: const EdgeInsets.only(top: 8.0),
                               child: Text('${fecha.day}/${fecha.month}', style: TextStyle(fontSize: 10, color: ac ? Colors.white60 : Colors.grey)),
                             );
                          }
                          return const Text('');
                        },
                      ),
                    ),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 40,
                        getTitlesWidget: (value, meta) => Text(value.toInt().toString(), style: TextStyle(fontSize: 10, color: ac ? Colors.white60 : Colors.grey)),
                      )
                    )
                  ),
                  borderData: FlBorderData(show: false),
                  lineBarsData: [
                    LineChartBarData(
                      spots: ultimosDatos.asMap().entries.map((e) {
                        double valor = 0.0;
                        try {
                           if (e.value.tipo == 'Presión') {
                             valor = double.tryParse(e.value.valor.split('/')[0]) ?? 0.0;
                           } else {
                             valor = double.tryParse(e.value.valor.replaceAll(',', '.')) ?? 0.0;
                           }
                        } catch (_) {}
                        return FlSpot(e.key.toDouble(), valor);
                      }).toList(),
                      isCurved: true,
                      color: color,
                      barWidth: 4,
                      dotData: FlDotData(show: true, getDotPainter: (spot, percent, bar, index) => FlDotCirclePainter(radius: 4, color: color, strokeWidth: 2, strokeColor: Colors.white)),
                      belowBarData: BarAreaData(show: true, gradient: LinearGradient(colors: [color.withOpacity(0.3), color.withOpacity(0.0)], begin: Alignment.topCenter, end: Alignment.bottomCenter)),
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
