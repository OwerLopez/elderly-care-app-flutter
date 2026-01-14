import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/app_theme.dart';
import '../../data/models/ficha_medica.dart';
import '../viewmodels/reminder_view_model.dart';
import 'main_screen.dart';

class InformacionMedicaScreen extends StatefulWidget {
  final bool esOnboarding;
  const InformacionMedicaScreen({super.key, this.esOnboarding = false});

  @override
  State<InformacionMedicaScreen> createState() => _InformacionMedicaScreenState();
}

class _InformacionMedicaScreenState extends State<InformacionMedicaScreen> {
  bool _editando = false;

  // Controllers
  final _sangreController = TextEditingController();
  final _alergiasController = TextEditingController();
  final _condicionesController = TextEditingController();
  final _pesoController = TextEditingController();
  final _alturaController = TextEditingController();
  final _seguroNroController = TextEditingController();
  final _seguroNombreController = TextEditingController();
  final _notasController = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.esOnboarding) _editando = true;
    final ficha = context.read<CuidadoViewModel>().fichaMedica;
    _cargarDatos(ficha);
  }

  void _cargarDatos(FichaMedica ficha) {
    _sangreController.text = ficha.tipoSangre;
    _alergiasController.text = ficha.alergias;
    _condicionesController.text = ficha.condiciones;
    _pesoController.text = ficha.peso;
    _alturaController.text = ficha.altura;
    _seguroNroController.text = ficha.numeroSeguro;
    _seguroNombreController.text = ficha.nombreSeguro;
    _notasController.text = ficha.notasDoctor;
  }

  void _guardar() async {
    final nuevaFicha = FichaMedica(
      tipoSangre: _sangreController.text,
      alergias: _alergiasController.text,
      condiciones: _condicionesController.text,
      peso: _pesoController.text,
      altura: _alturaController.text,
      numeroSeguro: _seguroNroController.text,
      nombreSeguro: _seguroNombreController.text,
      notasDoctor: _notasController.text,
    );

    await context.read<CuidadoViewModel>().actualizarFichaMedica(nuevaFicha);
    
    if (mounted) {
      if (widget.esOnboarding) {
        // Redirección al flujo principal tras completar el registro inicial.
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (context) => const MainScreen()),
          (route) => false,
        );
      } else {
        setState(() => _editando = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('✓ Ficha médica actualizada'), backgroundColor: Colors.green)
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(widget.esOnboarding ? 'Bienvenida' : 'Ficha Médica', style: const TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        automaticallyImplyLeading: !widget.esOnboarding,
        actions: [
          if (!widget.esOnboarding)
            IconButton(
              icon: Icon(_editando ? Icons.close : Icons.edit, color: Colors.blue),
              onPressed: () {
                if (_editando) {
                  _cargarDatos(context.read<CuidadoViewModel>().fichaMedica);
                }
                setState(() => _editando = !_editando);
              }
            )
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            _construirHeroCard(),
            const SizedBox(height: 32),
            _construirSeccion('INFORMACIÓN VITAL', Icons.favorite_rounded, [
              _construirCampo('Grupo Sanguíneo', _sangreController, 'Ej: O+', Icons.bloodtype, editable: _editando),
              Row(
                children: [
                  Expanded(child: _construirCampo('Peso (kg)', _pesoController, '70', Icons.monitor_weight_rounded, editable: _editando)),
                  const SizedBox(width: 16),
                  Expanded(child: _construirCampo('Altura (cm)', _alturaController, '170', Icons.height_rounded, editable: _editando)),
                ],
              ),
            ]),
            const SizedBox(height: 24),
            _construirSeccion('ALERGIAS Y CONDICIONES', Icons.warning_amber_rounded, [
              _construirCampo('Alergias', _alergiasController, 'Ej: Penicilina, Látex', Icons.warning_rounded, lineas: 2, editable: _editando),
              _construirCampo('Condiciones Crónicas', _condicionesController, 'Ej: Diabetes tipo 2, Hipertensión', Icons.healing_rounded, lineas: 2, editable: _editando),
            ]),
            const SizedBox(height: 24),
            _construirSeccion('SEGURO MÉDICO', Icons.shield_rounded, [
              _construirCampo('Aseguradora', _seguroNombreController, 'Nombre del seguro', Icons.business_rounded, editable: _editando),
              _construirCampo('Nº de Póliza / Carnet', _seguroNroController, '000-000-000', Icons.badge_rounded, editable: _editando),
            ]),
            const SizedBox(height: 24),
            _construirSeccion('NOTAS MÉDICAS', Icons.description_rounded, [
              _construirCampo('Observaciones adicionales', _notasController, 'Cualquier detalle que el médico deba saber', Icons.note_add_rounded, lineas: 4, editable: _editando),
            ]),
            if (_editando) ...[
              const SizedBox(height: 40),
              ElevatedButton(
                onPressed: _guardar,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue.shade600,
                  minimumSize: const Size(double.infinity, 64),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                ),
                child: Text(widget.esOnboarding ? 'Finalizar Registro' : 'Guardar Información', 
                    style: const TextStyle(fontSize: 18, color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ],
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _construirHeroCard() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.blue.shade600,
        borderRadius: BorderRadius.circular(32),
        boxShadow: [BoxShadow(color: Colors.blue.withOpacity(0.3), blurRadius: 20, offset: const Offset(0, 10))],
      ),
      child: Row(
        children: [
          Icon(Icons.medical_information_rounded, color: Colors.white, size: 48),
          SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(widget.esOnboarding ? '¡Hola! Completa tu perfil' : 'Ficha Técnica', 
                    style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
                Text(widget.esOnboarding 
                    ? 'Para darte el mejor cuidado, por favor completa estos datos básicos.' 
                    : 'Esta información es vital en caso de emergencia médica.', 
                    style: const TextStyle(color: Colors.white70, fontSize: 13)),
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _construirSeccion(String titulo, IconData icono, List<Widget> campos) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icono, size: 20, color: Colors.blue.shade600),
            const SizedBox(width: 8),
            Text(titulo, style: TextStyle(color: Colors.blue.shade600, fontWeight: FontWeight.bold, letterSpacing: 1.2, fontSize: 13)),
          ],
        ),
        const SizedBox(height: 16),
        ...campos,
      ],
    );
  }

  Widget _construirCampo(String label, TextEditingController controller, String hint, IconData icono, {int lineas = 1, bool editable = true}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (editable) ...[
            Text(label, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black87, fontSize: 15)),
            const SizedBox(height: 8),
            TextField(
              controller: controller,
              maxLines: lineas,
              decoration: InputDecoration(
                hintText: hint,
                prefixIcon: Icon(icono, color: Colors.grey),
                filled: true,
                fillColor: Colors.grey.shade50,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
              ),
            ),
          ] else ...[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: Colors.blue.shade50.withOpacity(0.3), borderRadius: BorderRadius.circular(16)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: TextStyle(color: Colors.blue.shade300, fontSize: 12, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(icono, size: 18, color: Colors.blue.shade400),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          controller.text.isEmpty ? 'No especificado' : controller.text,
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: controller.text.isEmpty ? Colors.grey : Colors.black87),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
