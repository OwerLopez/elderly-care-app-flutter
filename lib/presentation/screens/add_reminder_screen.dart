import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../data/models/reminder.dart';
import '../viewmodels/reminder_view_model.dart';

class AddReminderScreen extends StatefulWidget {
  final Recordatorio? recordatorio;
  const AddReminderScreen({super.key, this.recordatorio});

  @override
  State<AddReminderScreen> createState() => _AddReminderScreenState();
}

class _AddReminderScreenState extends State<AddReminderScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _tituloCtrl;
  late TextEditingController _descCtrl;
  late TextEditingController _instruccionCtrl;
  // Controladores de Stock
  late TextEditingController _stockCtrl;
  late TextEditingController _dosisCtrl;
  bool _avisarStock = false;
  bool _esRecurrente = false;

  late TimeOfDay _hora;
  late DateTime _fecha;
  TipoRecordatorio _tipo = TipoRecordatorio.medicacion;

  @override
  void initState() {
    super.initState();
    _tituloCtrl = TextEditingController(text: widget.recordatorio?.titulo ?? '');
    _descCtrl = TextEditingController(text: widget.recordatorio?.descripcion ?? '');
    _instruccionCtrl = TextEditingController(text: widget.recordatorio?.instruccion ?? '');
    
    // Inicializar valores de stock
    _stockCtrl = TextEditingController(text: (widget.recordatorio?.stockActual ?? 0).toString());
    _dosisCtrl = TextEditingController(text: (widget.recordatorio?.dosis ?? 1).toString());
    _avisarStock = widget.recordatorio?.avisarBajoStock ?? false;
    _esRecurrente = widget.recordatorio?.esRecurrente ?? false;

    _hora = widget.recordatorio?.hora ?? const TimeOfDay(hour: 8, minute: 0);
    _fecha = widget.recordatorio?.fecha ?? DateTime.now();
    _tipo = widget.recordatorio?.tipo ?? TipoRecordatorio.medicacion;
  }

  @override
  void dispose() {
    _tituloCtrl.dispose();
    _descCtrl.dispose();
    _instruccionCtrl.dispose();
    _stockCtrl.dispose();
    _dosisCtrl.dispose();
    super.dispose();
  }

  Future<void> _guardar() async {
    if (_formKey.currentState?.validate() ?? false) {
      try {
        final viewModel = context.read<CuidadoViewModel>();
        final nuevo = Recordatorio(
          id: widget.recordatorio?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
          titulo: _tituloCtrl.text.trim(),
          descripcion: _descCtrl.text.trim(),
          instruccion: _instruccionCtrl.text.trim(),
          hora: _hora,
          tipo: _tipo,
          fecha: _fecha,
          estado: widget.recordatorio?.estado ?? EstadoRecordatorio.pendiente,
          // Datos de Stock
          stockActual: _tipo == TipoRecordatorio.medicacion ? (int.tryParse(_stockCtrl.text) ?? 0) : 0,
          dosis: _tipo == TipoRecordatorio.medicacion ? (int.tryParse(_dosisCtrl.text) ?? 1) : 1,
          avisarBajoStock: _tipo == TipoRecordatorio.medicacion ? _avisarStock : false,
          esRecurrente: _esRecurrente,
        );

        await viewModel.agregarRecordatorio(nuevo);
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(widget.recordatorio == null ? '✓ Recordatorio creado' : '✓ Cambios guardados'),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
          ),
        );
        Navigator.pop(context);
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(widget.recordatorio == null ? 'Nueva Tarea' : 'Editar Tarea', 
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 24, color: theme.colorScheme.onSurface)),
        centerTitle: true,
        leading: IconButton(
          icon: Icon(Icons.close_rounded, color: theme.colorScheme.onSurface), 
          onPressed: () => Navigator.pop(context)
        ),
        elevation: 0,
        backgroundColor: Colors.transparent,
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            children: [
              const SizedBox(height: 12),
              _construirSeccion('DETALLES', Icons.edit_note_rounded, theme),
              _construirCampo(
                '¿Qué recordamos?', 
                _tituloCtrl, 
                'Ej: Pastilla roja, Cita médica...',
                theme,
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Escribe algo' : null,
              ),
              const SizedBox(height: 20),
              _construirCampo(
                'Nota de consumo', 
                _descCtrl, 
                'Ej: 1 al día, En ayunas...',
                theme,
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Indica cómo tomarlo' : null,
              ),
              const SizedBox(height: 20),
              _construirCampo(
                'Instrucciones', 
                _instruccionCtrl, 
                'Notas adicionales...',
                theme,
                maxLines: 2,
              ),
              const SizedBox(height: 32),
              _construirSeccion('CATEGORÍA', Icons.category_outlined, theme),
              _construirSelectorTipo(theme),
              // Sección de Stock solo para medicamentos
              if (_tipo == TipoRecordatorio.medicacion) ...[
                const SizedBox(height: 32),
                _construirSeccion('CONTROL DE INVENTARIO', Icons.inventory_2_rounded, theme),
                Row(
                  children: [
                    Expanded(
                      child: _construirCampo(
                        'Stock (Uds)', 
                        _stockCtrl, 
                        '30', 
                        theme,
                        validator: (v) => (v == null || v.isEmpty) ? 'Requerido' : null, 
                        keyboardType: TextInputType.number
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: _construirCampo(
                        'Dosis (Uds)', 
                        _dosisCtrl, 
                        '1', 
                        theme,
                        validator: (v) => (v == null || v.isEmpty) ? 'Requerido' : null, 
                        keyboardType: TextInputType.number
                      ),
                    ),
                  ],
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text('Avisar si queda poco', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: theme.colorScheme.onSurface)),
                  value: _avisarStock,
                  activeColor: isDark ? Colors.yellow : Colors.blue,
                  activeTrackColor: isDark ? Colors.yellow.withOpacity(0.5) : null,
                  onChanged: (v) => setState(() => _avisarStock = v),
                ),
              ],
              const SizedBox(height: 32),
              _construirSeccion('FECHA Y HORA', Icons.calendar_month_rounded, theme),
              _construirDateTimePicker(theme),
              const SizedBox(height: 16),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text('Repetir todos los días', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: theme.colorScheme.onSurface)),
                subtitle: const Text('Se reprogramará automáticamente para mañana al confirmar'),
                value: _esRecurrente,
                activeColor: isDark ? Colors.yellow : Colors.blue,
                onChanged: (v) => setState(() => _esRecurrente = v),
              ),
              const SizedBox(height: 40),
              Padding(
                padding: const EdgeInsets.only(bottom: 40),
                child: ElevatedButton(
                  onPressed: _guardar,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: theme.primaryColor, 
                    minimumSize: const Size(double.infinity, 64), 
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                    side: isDark ? const BorderSide(color: Colors.white, width: 2) : BorderSide.none,
                    foregroundColor: isDark ? Colors.black : Colors.white,
                  ),
                  child: Text(
                    widget.recordatorio == null ? 'GUARDAR' : 'ACTUALIZAR', 
                    style: TextStyle(color: isDark ? Colors.black : Colors.white, fontSize: 18, fontWeight: FontWeight.bold)
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _construirSeccion(String t, IconData i, ThemeData theme) {
    bool isDark = theme.brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          Icon(i, size: 14, color: isDark ? Colors.yellow : Colors.blue.shade300),
          const SizedBox(width: 8),
          Text(t, style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: isDark ? Colors.yellow : Colors.blue.shade300, letterSpacing: 1.2)),
        ],
      ),
    );
  }

  Widget _construirCampo(String label, TextEditingController ctrl, String hint, ThemeData theme, {String? Function(String?)? validator, int maxLines = 1, TextInputType? keyboardType}) {
    bool isDark = theme.brightness == Brightness.dark;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: theme.colorScheme.onSurface)),
        const SizedBox(height: 8),
        TextFormField(
          controller: ctrl,
          validator: validator,
          maxLines: maxLines,
          keyboardType: keyboardType,
          style: TextStyle(color: isDark ? Colors.white : Colors.black),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(color: isDark ? Colors.grey : null),
            filled: true,
            fillColor: isDark ? Colors.grey.shade900 : Colors.grey.shade50,
            contentPadding: const EdgeInsets.all(18),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: isDark ? const BorderSide(color: Colors.white24) : BorderSide.none),
            enabledBorder: isDark ? OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: Colors.white24)) : null,
          ),
        ),
      ],
    );
  }

  Widget _construirSelectorTipo(ThemeData theme) {
    bool isDark = theme.brightness == Brightness.dark;
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: TipoRecordatorio.values.map((t) {
        bool sel = _tipo == t;
        Color activeColor = isDark ? Colors.yellow : Colors.blue.shade600;
        Color activeText = isDark ? Colors.black : Colors.white;
        
        return InkWell(
          onTap: () => setState(() => _tipo = t),
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: sel ? activeColor : (isDark ? Colors.grey.shade900 : Colors.white),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: sel ? activeColor : (isDark ? Colors.white24 : Colors.grey.shade300), width: 2),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(_obtenerIcono(t), size: 18, color: sel ? activeText : (isDark ? Colors.white70 : Colors.grey)),
                const SizedBox(width: 8),
                Text(_traducirTipo(t), style: TextStyle(color: sel ? activeText : (isDark ? Colors.white : Colors.grey.shade700), fontWeight: FontWeight.bold)),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  String _traducirTipo(TipoRecordatorio t) {
    switch (t) {
      case TipoRecordatorio.medicacion: return 'Medicina';
      case TipoRecordatorio.cita: return 'Cita';
      case TipoRecordatorio.signosVitales: return 'Salud';
      case TipoRecordatorio.actividad: return 'Actividad';
    }
  }

  IconData _obtenerIcono(TipoRecordatorio t) {
    switch (t) {
      case TipoRecordatorio.medicacion: return Icons.medication_rounded;
      case TipoRecordatorio.cita: return Icons.calendar_today_rounded;
      case TipoRecordatorio.signosVitales: return Icons.monitor_heart_rounded;
      case TipoRecordatorio.actividad: return Icons.directions_run_rounded;
    }
  }

  Widget _construirDateTimePicker(ThemeData theme) {
    bool isDark = theme.brightness == Brightness.dark;
    Color containerColor = isDark ? Colors.grey.shade900 : Colors.blue.shade50.withOpacity(0.5);
    Color borderColor = isDark ? Colors.white24 : Colors.blue.shade100;
    Color iconColor = isDark ? Colors.yellow : Colors.blue;
    Color valueColor = isDark ? Colors.white : Colors.blue;
    Color labelColor = isDark ? Colors.white70 : Colors.blueGrey;

    return Column(
      children: [
        InkWell(
          onTap: () async {
            final DateTime? picked = await showDatePicker(
              context: context,
              initialDate: _fecha,
              firstDate: DateTime.now().subtract(const Duration(days: 365)),
              lastDate: DateTime.now().add(const Duration(days: 365 * 5)),
              builder: (context, child) {
                 return Theme(
                   data: theme.copyWith(
                     colorScheme: isDark ? const ColorScheme.dark(primary: Colors.yellow, onPrimary: Colors.black, surface: Colors.black, onSurface: Colors.white) : theme.colorScheme,
                   ),
                   child: child!,
                 );
              }
            );
            if (picked != null) setState(() => _fecha = picked);
          },
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: containerColor,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: borderColor),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Fecha', style: TextStyle(fontSize: 14, color: labelColor)),
                    Text(DateFormat('EEEE, d MMMM', 'es').format(_fecha), style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: valueColor)),
                  ],
                ),
                Icon(Icons.calendar_month_rounded, color: iconColor, size: 28),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        InkWell(
          onTap: () async {
            final TimeOfDay? picked = await showTimePicker(
              context: context,
              initialTime: _hora,
               builder: (context, child) {
                 return Theme(
                   data: theme.copyWith(
                     colorScheme: isDark ? const ColorScheme.dark(primary: Colors.yellow, onPrimary: Colors.black, surface: Colors.black, onSurface: Colors.white) : theme.colorScheme,
                     timePickerTheme: isDark ? const TimePickerThemeData(dialBackgroundColor: Colors.grey, dialHandColor: Colors.yellow, hourMinuteTextColor: Colors.white) : theme.timePickerTheme,
                   ),
                   child: child!,
                 );
              }
            );
            if (picked != null) setState(() => _hora = picked);
          },
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: containerColor,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: borderColor),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Hora', style: TextStyle(fontSize: 14, color: labelColor)),
                    Text(_hora.format(context), style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: valueColor)),
                  ],
                ),
                Icon(Icons.access_time_rounded, color: iconColor, size: 28),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
