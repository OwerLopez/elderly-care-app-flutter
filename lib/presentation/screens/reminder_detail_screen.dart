import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../data/models/reminder.dart';
import '../../core/app_theme.dart';
import '../viewmodels/reminder_view_model.dart';

class ReminderDetailScreen extends StatelessWidget {
  final Recordatorio recordatorio;

  const ReminderDetailScreen({super.key, required this.recordatorio});

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<CuidadoViewModel>();

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(icon: const Icon(Icons.arrow_back_ios_new, color: Colors.blue), onPressed: () => Navigator.pop(context)),
        title: const Text('Detalle del Recordatorio', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            children: [
              const SizedBox(height: 32),
              _construirIlustracion(),
              const SizedBox(height: 32),
              Text(recordatorio.titulo, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold), textAlign: TextAlign.center),
              const SizedBox(height: 8),
              Text(
                '${DateFormat('EEEE, d MMMM', 'es').format(recordatorio.fecha)}, ${recordatorio.hora.format(context)} • ${recordatorio.descripcion}',
                style: const TextStyle(fontSize: 18, color: AppTheme.textoGris),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 48),
              _construirTarjetaInstruccion(),
              const SizedBox(height: 48),
              _construirBotonesAccion(context, viewModel),
              const SizedBox(height: 24),
              TextButton(
                onPressed: () async {
                  await viewModel.omitirRecordatorio(recordatorio.id);
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Recordatorio marcado como Omitido'), backgroundColor: Colors.orange),
                    );
                    Navigator.pop(context);
                  }
                }, 
                child: const Text('No pude tomarlo', style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold))
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _construirIlustracion() {
    return Container(
      height: 140, width: 140,
      decoration: BoxDecoration(
        color: Colors.blue.shade50,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.blue.shade100, width: 2),
      ),
      child: Center(
        child: Icon(_obtenerIcono(recordatorio.tipo), size: 70, color: Colors.blue.shade400),
      ),
    );
  }

  Widget _construirTarjetaInstruccion() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.blue.shade400.withOpacity(0.08),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.blue.shade100),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.info_outline_rounded, color: Colors.blue.shade600),
              const SizedBox(width: 12),
              Text('Instrucción', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.blue.shade600)),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            recordatorio.instruccion.isEmpty ? 'Toma esta medicación siguiendo las indicaciones de tu médico.' : recordatorio.instruccion,
            style: const TextStyle(fontSize: 16, height: 1.5, color: Colors.black87),
          ),
        ],
      ),
    );
  }

  Widget _construirBotonesAccion(BuildContext context, CuidadoViewModel viewModel) {
    return Column(
      children: [
        ElevatedButton(
          onPressed: () async {
            if (viewModel.confirmacionSeguridad) {
              final confirmar = await showDialog<bool>(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Confirmar Toma', style: TextStyle(fontWeight: FontWeight.bold)),
                  content: const Text('¿Estás seguro de que has tomado esta medicación?'),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('CANCELAR')),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.blue, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                      onPressed: () => Navigator.pop(context, true), 
                      child: const Text('SÍ, LA TOMÉ', style: TextStyle(color: Colors.white)),
                    ),
                  ],
                ),
              );
              if (confirmar != true) return;
            }
            
            await viewModel.confirmarRecordatorio(recordatorio.id);
            if (context.mounted) Navigator.pop(context);
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.blue.shade600,
            minimumSize: const Size(double.infinity, 64),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            elevation: 0,
          ),
          child: const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.check_circle_rounded, color: Colors.white),
              SizedBox(width: 12),
              Text('Confirmar Toma', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
            ],
          ),
        ),
        if (viewModel.opcionPosponer) ...[
          const SizedBox(height: 16),
          OutlinedButton(
            onPressed: () {
              viewModel.posponerRecordatorio(recordatorio.id, 10);
              Navigator.pop(context);
            },
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(double.infinity, 64),
              side: BorderSide(color: Colors.grey.shade200, width: 2),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            ),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.access_time_rounded, color: Colors.grey),
                SizedBox(width: 12),
                Text('Posponer 10 min', style: TextStyle(color: Colors.black87, fontSize: 18, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
        ],
      ],
    );
  }

  IconData _obtenerIcono(TipoRecordatorio tipo) {
    switch (tipo) {
      case TipoRecordatorio.medicacion: return Icons.medication_rounded;
      case TipoRecordatorio.cita: return Icons.calendar_today_rounded;
      case TipoRecordatorio.signosVitales: return Icons.monitor_heart_rounded;
      default: return Icons.directions_run_rounded;
    }
  }
}
