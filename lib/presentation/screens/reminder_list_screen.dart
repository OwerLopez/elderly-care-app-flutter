import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/app_theme.dart';
import '../viewmodels/reminder_view_model.dart';
import '../../data/models/reminder.dart';
import 'reminder_detail_screen.dart';
import 'add_reminder_screen.dart';

class ReminderListScreen extends StatefulWidget {
  const ReminderListScreen({super.key});

  @override
  State<ReminderListScreen> createState() => _ReminderListScreenState();
}

class _ReminderListScreenState extends State<ReminderListScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  TipoRecordatorio? _filtroTipo;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  Widget _construirOpcionFiltro(BuildContext ctx, String texto, TipoRecordatorio? valor) {
    bool seleccionado = _filtroTipo == valor;
    return ListTile(
      title: Text(texto, style: TextStyle(fontWeight: seleccionado ? FontWeight.bold : FontWeight.normal, color: seleccionado ? Colors.blue : Colors.black87)),
      leading: Icon(seleccionado ? Icons.check_circle_rounded : Icons.circle_outlined, color: seleccionado ? Colors.blue : Colors.grey),
      onTap: () {
        setState(() => _filtroTipo = valor);
        Navigator.pop(ctx);
      },
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<CuidadoViewModel>();

    return Scaffold(
      backgroundColor: const Color(0xFFF9FAFB),
      appBar: AppBar(
        title: const Text('Agenda Médica', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        leading: IconButton(icon: const Icon(Icons.arrow_back_ios_new, size: 20), onPressed: () => Navigator.pop(context)),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list_rounded), 
            onPressed: () {
              showModalBottomSheet(
                context: context,
                backgroundColor: Colors.transparent,
                builder: (ctx) => Container(
                  decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('Filtrar por Tipo', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 24),
                      _construirOpcionFiltro(ctx, 'Todos', null),
                      _construirOpcionFiltro(ctx, 'Medicamentos', TipoRecordatorio.medicacion),
                      _construirOpcionFiltro(ctx, 'Citas Médicas', TipoRecordatorio.cita),
                      _construirOpcionFiltro(ctx, 'Signos Vitales', TipoRecordatorio.signosVitales),
                      _construirOpcionFiltro(ctx, 'Actividad Física', TipoRecordatorio.actividad),
                    ],
                  ),
                ),
              );
            }
          ),
        ],
        elevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.black,
      ),
      body: Column(
        children: [
          _construirTabs(),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _construirListaFiltrada(viewModel, (r) {
                  final hoy = DateTime.now();
                  return r.fecha.year == hoy.year && 
                         r.fecha.month == hoy.month && 
                         r.fecha.day == hoy.day;
                }),
                _construirListaFiltrada(viewModel, (r) {
                  final hoy = DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day);
                  final recordatorioFecha = DateTime(r.fecha.year, r.fecha.month, r.fecha.day);
                  return recordatorioFecha.isAfter(hoy);
                }),
                _construirListaFiltrada(viewModel, (r) => true),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const AddReminderScreen())),
        label: const Text('Añadir', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        backgroundColor: Colors.blue.shade600,
      ),
    );
  }

  Widget _construirTabs() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      height: 50,
      decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.grey.shade200)),
      child: TabBar(
        controller: _tabController,
        indicator: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 4, offset: const Offset(0, 2))]),
        labelColor: Colors.blue.shade600,
        unselectedLabelColor: Colors.grey.shade600,
        labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
        indicatorPadding: const EdgeInsets.all(4),
        dividerColor: Colors.transparent,
        tabs: const [Tab(text: 'Hoy'), Tab(text: 'Próximos'), Tab(text: 'Todos')],
      ),
    );
  }

  Widget _construirListaFiltrada(CuidadoViewModel viewModel, bool Function(Recordatorio) filtro) {
    final listaBase = viewModel.recordatorios.where(filtro);
    final lista = _filtroTipo == null ? listaBase.toList() : listaBase.where((r) => r.tipo == _filtroTipo).toList();
    
    if (lista.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(color: Colors.grey.shade50, shape: BoxShape.circle),
              child: Icon(Icons.event_busy_rounded, size: 64, color: Colors.grey.shade300),
            ),
            const SizedBox(height: 16),
            Text('No hay nada programado aquí', style: TextStyle(color: Colors.grey.shade500, fontSize: 16, fontWeight: FontWeight.w500)),
          ],
        ),
      );
    }

    final manana = lista.where((r) => r.hora.hour < 12).toList();
    final tarde = lista.where((r) => r.hora.hour >= 12 && r.hora.hour < 18).toList();
    final noche = lista.where((r) => r.hora.hour >= 18).toList();

    return Scrollbar(
      thickness: 6,
      radius: const Radius.circular(10),
      child: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        children: [
          if (manana.isNotEmpty) _construirSeccion('POR LA MAÑANA', manana),
          if (tarde.isNotEmpty) _construirSeccion('DURANTE LA TARDE', tarde),
          if (noche.isNotEmpty) _construirSeccion('EN LA NOCHE', noche),
          const SizedBox(height: 100),
        ],
      ),
    );
  }

  Widget _construirSeccion(String titulo, List<Recordatorio> lista) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 24, bottom: 12, left: 4),
          child: Text(titulo, style: TextStyle(color: Colors.blue.shade300, fontWeight: FontWeight.bold, fontSize: 12, letterSpacing: 1.2)),
        ),
        ...lista.map((r) => _construirTarjetaRecordatorio(r)),
      ],
    );
  }

  Widget _construirTarjetaRecordatorio(Recordatorio r) {
    final esCompletado = r.estado == EstadoRecordatorio.confirmado;

    return Dismissible(
      key: Key(r.id),
      direction: DismissDirection.endToStart,
      background: Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(color: Colors.red.shade400, borderRadius: BorderRadius.circular(24)),
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 24),
        child: const Icon(Icons.delete_outline_rounded, color: Colors.white, size: 28),
      ),
      onDismissed: (_) => context.read<CuidadoViewModel>().eliminarRecordatorio(r.id),
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: r.estaVencido ? Colors.red.shade50 : Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: esCompletado ? Colors.green.shade100 : (r.estaVencido ? Colors.red.shade200 : Colors.transparent), width: 2),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 4))],
        ),
        child: InkWell(
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => ReminderDetailScreen(recordatorio: r))),
          borderRadius: BorderRadius.circular(24),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(color: _obtenerColor(r.tipo).withOpacity(0.1), borderRadius: BorderRadius.circular(16)),
                  child: Icon(_obtenerIcono(r.tipo), color: _obtenerColor(r.tipo), size: 24),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(r.titulo, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17, decoration: esCompletado ? TextDecoration.lineThrough : null, color: esCompletado ? Colors.grey : (r.estaVencido ? Colors.red.shade900 : Colors.black87))),
                      const SizedBox(height: 4),
                      Text(r.descripcion, style: TextStyle(color: Colors.grey.shade500, fontSize: 14)),
                       const SizedBox(height: 12),
                      _construirBadgeEstado(r),
                      if (r.esRecurrente && !esCompletado)
                        Padding(
                          padding: const EdgeInsets.only(top: 8.0),
                          child: Text('🔁 Se repite diariamente', style: TextStyle(color: Colors.blue.shade700, fontSize: 11, fontWeight: FontWeight.bold)),
                        ),
                      if (r.tipo == TipoRecordatorio.medicacion && r.avisarBajoStock && r.stockActual <= r.umbralAviso)
                        Padding(
                          padding: const EdgeInsets.only(top: 8.0),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(color: Colors.red.shade50, borderRadius: BorderRadius.circular(8), border: Border.all(color: Colors.red.shade200)),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.warning_amber_rounded, size: 14, color: Colors.red.shade700),
                                const SizedBox(width: 4),
                                Text('Quedan ${r.stockActual}', style: TextStyle(color: Colors.red.shade700, fontSize: 11, fontWeight: FontWeight.bold)),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(r.hora.format(context), style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: r.estaVencido ? Colors.red : Colors.blue)),
                    const SizedBox(height: 8),
                    if (!esCompletado) 
                      IconButton(
                        icon: const Icon(Icons.check_circle_outline_rounded, color: Colors.green, size: 28),
                        onPressed: () => context.read<CuidadoViewModel>().confirmarRecordatorio(r.id),
                      )
                    else
                      const Icon(Icons.check_circle_rounded, color: Colors.green, size: 28),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _construirBadgeEstado(Recordatorio r) {
    bool estaVencido = r.estaVencido;
    EstadoRecordatorio estado = r.estado;
    Color color = Colors.grey;
    String texto = '';
    
    switch (estado) {
      case EstadoRecordatorio.confirmado:
        color = Colors.green;
        texto = '✓ Tomado';
        break;
      case EstadoRecordatorio.pospuesto:
        color = Colors.orange;
        texto = '⏰ Pospuesto';
        break;
      default:
        if (estaVencido) {
           color = Colors.red;
           texto = '⚠️ Vencido';
        } else {
           color = Colors.blue.shade300;
           texto = '● Pendiente';
        }
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(20)),
      child: Text(texto, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 11)),
    );
  }

  Color _obtenerColor(TipoRecordatorio tipo) {
    switch (tipo) {
      case TipoRecordatorio.medicacion: return Colors.blue.shade400;
      case TipoRecordatorio.cita: return Colors.purple.shade400;
      case TipoRecordatorio.signosVitales: return Colors.red.shade400;
      default: return Colors.green.shade400;
    }
  }

  IconData _obtenerIcono(TipoRecordatorio tipo) {
    switch (tipo) {
      case TipoRecordatorio.medicacion: return Icons.medication_rounded;
      case TipoRecordatorio.cita: return Icons.calendar_today_rounded;
      case TipoRecordatorio.signosVitales: return Icons.favorite_rounded;
      default: return Icons.directions_run_rounded;
    }
  }
}
