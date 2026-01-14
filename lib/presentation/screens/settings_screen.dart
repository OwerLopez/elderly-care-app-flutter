import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/app_theme.dart';
import '../viewmodels/reminder_view_model.dart';
import '../../core/notification_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late double _volumen;
  late String _tamanoTexto;
  late bool _contraste;
  late String _tono;
  late bool _confirmacion;
  late bool _posponer;

  @override
  void initState() {
    super.initState();
    final viewModel = context.read<CuidadoViewModel>();
    _volumen = viewModel.volumen;
    _tamanoTexto = viewModel.tamanoTexto;
    _contraste = viewModel.altoContraste;
    _tono = viewModel.tonoAlerta;
    _confirmacion = viewModel.confirmacionSeguridad;
    _posponer = viewModel.opcionPosponer;
  }

  void _guardar() {
    context.read<CuidadoViewModel>().actualizarAjustes(
      vol: _volumen,
      tam: _tamanoTexto,
      con: _contraste,
      tono: _tono,
      conf: _confirmacion,
      posp: _posponer,
    );
    
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('✓ Configuración guardada correctamente'),
        backgroundColor: Colors.green,
        behavior: SnackBarBehavior.floating,
      ),
    );
    Future.delayed(const Duration(milliseconds: 500), () => Navigator.pop(context));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text('Configuración', style: TextStyle(fontWeight: FontWeight.bold, color: theme.colorScheme.onSurface)),
        centerTitle: true,
        leading: IconButton(icon: Icon(Icons.close_rounded, color: theme.colorScheme.onSurface), onPressed: () => Navigator.pop(context)),
        elevation: 0,
        backgroundColor: Colors.transparent,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _construirAsistenteCard(theme),
            const SizedBox(height: 32),
            _construirSeccion('ACCESIBILIDAD VISUAL', Icons.visibility_rounded, theme),
            _construirOpcionTamano(theme),
            _construirSwitch('Alto contraste', 'Mejora la legibilidad de los textos', _contraste, (v) => setState(() => _contraste = v), theme),
            const SizedBox(height: 32),
            _construirSeccion('ALERTAS Y SONIDOS', Icons.volume_up_rounded, theme),
            _construirSlider('Volumen de voz y avisos', _volumen, theme),
            _construirOpcionTono(theme),
            const SizedBox(height: 32),
            _construirSeccion('GESTIÓN DE TOMAS', Icons.medical_services_rounded, theme),
            _construirSwitch('Confirmación de seguridad', 'Evita marcar medicinas por error', _confirmacion, (v) => setState(() => _confirmacion = v), theme),
            _construirSwitch('Opción de posponer', 'Permite retrasar tomas 10 minutos', _posponer, (v) => setState(() => _posponer = v), theme),
            const SizedBox(height: 48),
            ElevatedButton(
              onPressed: _guardar,
              style: ElevatedButton.styleFrom(
                backgroundColor: theme.primaryColor, 
                minimumSize: const Size(double.infinity, 64), 
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                elevation: 0,
                side: isDark ? const BorderSide(color: Colors.white, width: 2) : BorderSide.none,
              ),
              child: Text('Guardar cambios', style: TextStyle(color: isDark ? Colors.black : Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
            ),
            const SizedBox(height: 16),
            Center(
              child: TextButton(
                onPressed: () => Navigator.pop(context), 
                child: Text('Descartar cambios', style: TextStyle(color: isDark ? Colors.white70 : Colors.grey, fontWeight: FontWeight.w600))
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }


  Widget _construirAsistenteCard(ThemeData theme) {
    bool isDark = theme.brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: isDark ? null : LinearGradient(colors: [Colors.blue.shade50.withOpacity(0.5), Colors.white]),
        color: isDark ? Colors.grey.shade900 : null,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: isDark ? Colors.white24 : Colors.blue.shade50),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: isDark ? Colors.black : Colors.white, shape: BoxShape.circle),
            child: Icon(Icons.accessibility_new_rounded, color: isDark ? Colors.white : Colors.blue, size: 32),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Modo Accesible', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: theme.colorScheme.onSurface)),
                Text('Ajustes pensados para tu comodidad visual y auditiva.', style: TextStyle(fontSize: 14, color: isDark ? Colors.white70 : AppTheme.textoGris)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _construirSeccion(String t, IconData i, ThemeData theme) {
    bool isDark = theme.brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.only(bottom: 20), 
      child: Row(
        children: [
          Icon(i, size: 18, color: isDark ? Colors.yellow : Colors.blue.shade300), 
          const SizedBox(width: 8), 
          Text(t, style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: isDark ? Colors.yellow : Colors.blue.shade300, letterSpacing: 1.2))
        ]
      )
    );
  }

  Widget _construirOpcionTamano(ThemeData theme) {
    final opciones = ['Normal', 'Grande', 'Extra'];
    bool isDark = theme.brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Tamaño del texto', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17, color: theme.colorScheme.onSurface)),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(color: isDark ? Colors.grey.shade900 : Colors.grey.shade100, borderRadius: BorderRadius.circular(16)),
            child: Row(
              children: opciones.map((o) {
                bool esSel = _tamanoTexto == o;
                return Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _tamanoTexto = o),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: esSel ? (isDark ? Colors.white : Colors.white) : Colors.transparent, 
                        borderRadius: BorderRadius.circular(12), 
                        boxShadow: esSel ? [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 4, offset: const Offset(0, 2))] : null
                      ),
                      child: Text(o, style: TextStyle(color: esSel ? (isDark ? Colors.black : Colors.blue) : (isDark ? Colors.grey : Colors.grey.shade600), fontWeight: FontWeight.bold, fontSize: 15)),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _construirSwitch(String t, String s, bool v, Function(bool) onChanged, ThemeData theme) {
    bool isDark = theme.brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start, 
              children: [
                Text(t, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17, color: theme.colorScheme.onSurface)), 
                const SizedBox(height: 4),
                Text(s, style: TextStyle(color: isDark ? Colors.white70 : AppTheme.textoGris.withOpacity(0.7), fontSize: 14))
              ]
            )
          ),
          Switch.adaptive(
            value: v, 
            onChanged: onChanged, 
            activeColor: isDark ? Colors.yellow : Colors.blue,
            activeTrackColor: isDark ? Colors.yellow.withOpacity(0.5) : Colors.blue.shade100,
          ),
        ],
      ),
    );
  }

  Widget _construirSlider(String t, double v, ThemeData theme) {
    bool isDark = theme.brightness == Brightness.dark;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween, 
          children: [
            Text(t, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17, color: theme.colorScheme.onSurface)), 
            Text('${(v * 100).toInt()}%', style: TextStyle(color: isDark ? Colors.yellow : Colors.blue, fontWeight: FontWeight.bold))
          ]
        ),
        Slider(
          value: v, 
          onChanged: (val) => setState(() => _volumen = val), 
          activeColor: isDark ? Colors.yellow : Colors.blue, 
          inactiveColor: isDark ? Colors.grey.shade800 : Colors.blue.shade50,
        ),
      ],
    );
  }

  Widget _construirOpcionTono(ThemeData theme) {
    final tonos = ['Campanas Suaves', 'Alerta Clásica', 'Zen', 'Vibración'];
    bool isDark = theme.brightness == Brightness.dark;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text('Tono de alerta', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17, color: theme.colorScheme.onSurface)),
      subtitle: Text(_tono, style: TextStyle(color: isDark ? Colors.white70 : AppTheme.textoGris)),
      trailing: Icon(Icons.arrow_forward_ios_rounded, size: 16, color: isDark ? Colors.white24 : Colors.grey),
      onTap: () {
        showModalBottomSheet(
          context: context,
          backgroundColor: isDark ? Colors.grey.shade900 : Colors.white,
          shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
          builder: (context) => Container(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Elige un tono', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: theme.colorScheme.onSurface)),
                const SizedBox(height: 16),
                ...tonos.map((t) => ListTile(
                  title: Text(t, style: TextStyle(fontWeight: _tono == t ? FontWeight.bold : FontWeight.normal, color: _tono == t ? (isDark ? Colors.yellow : Colors.blue) : theme.colorScheme.onSurface)),
                  trailing: _tono == t ? Icon(Icons.check_circle_rounded, color: isDark ? Colors.yellow : Colors.blue) : null,
                  onTap: () {
                    setState(() => _tono = t);
                    Navigator.pop(context);
                  },
                )),
              ],
            ),
          ),
        );
      },
    );
  }
}
