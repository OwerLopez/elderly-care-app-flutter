import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/app_theme.dart';
import '../viewmodels/reminder_view_model.dart';
import '../../data/models/contacto.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';

class EditContactScreen extends StatefulWidget {
  final Contacto? contacto;
  const EditContactScreen({super.key, this.contacto});

  @override
  State<EditContactScreen> createState() => _EditContactScreenState();
}

class _EditContactScreenState extends State<EditContactScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nombreCtrl;
  late TextEditingController _telefonoCtrl;
  late TextEditingController _correoCtrl;
  String _relacion = 'Familiar';
  String? _pickedImagePath;

  @override
  void initState() {
    super.initState();
    _nombreCtrl = TextEditingController(text: widget.contacto?.nombre ?? '');
    _telefonoCtrl = TextEditingController(text: widget.contacto?.telefono ?? '');
    _correoCtrl = TextEditingController(text: widget.contacto?.correo ?? '');
    _relacion = widget.contacto?.relacion ?? 'Familiar';
  }

  @override
  void dispose() {
    _nombreCtrl.dispose();
    _telefonoCtrl.dispose();
    _correoCtrl.dispose();
    super.dispose();
  }

  void _guardar() async {
    if (_formKey.currentState!.validate()) {
      final viewModel = context.read<CuidadoViewModel>();
      final nuevo = Contacto(
        id: widget.contacto?.id ?? DateTime.now().toString(),
        nombre: _nombreCtrl.text.trim(),
        relacion: _relacion,
        telefono: _telefonoCtrl.text.trim(),
        correo: _correoCtrl.text.trim(),
        imagenUrl: _pickedImagePath ?? widget.contacto?.imagenUrl ?? 'https://i.pravatar.cc/150?u=${DateTime.now().millisecondsSinceEpoch}',
      );
      
      await viewModel.agregarContacto(nuevo);
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(widget.contacto == null ? '✓ Contacto añadido' : '✓ Contacto actualizado'),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
          ),
        );
        Navigator.pop(context);
      }
    }
  }

  void _borrar() {
    if (widget.contacto != null) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('¿Eliminar contacto?'),
          content: const Text('Esta acción no se puede deshacer.'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
            TextButton(
              onPressed: () {
                context.read<CuidadoViewModel>().eliminarContacto(widget.contacto!.id);
                Navigator.pop(context);
                Navigator.pop(context);
              }, 
              child: const Text('Eliminar', style: TextStyle(color: Colors.red))
            ),
          ],
        ),
      );
    }
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final image = await picker.pickImage(source: ImageSource.gallery, imageQuality: 70);
    if (image != null) {
      setState(() => _pickedImagePath = image.path);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(widget.contacto == null ? 'Añadir Contacto' : 'Editar Contacto', style: const TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        leading: IconButton(icon: const Icon(Icons.close_rounded), onPressed: () => Navigator.pop(context)),
        actions: [
          if (widget.contacto != null)
            IconButton(onPressed: _borrar, icon: const Icon(Icons.delete_outline_rounded, color: Colors.red)),
        ],
        elevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.black,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              const SizedBox(height: 24),
              _construirAvatarEdit(),
              const SizedBox(height: 32),
              _construirCampo(
                'Nombre completo', 
                _nombreCtrl, 
                Icons.person_outline_rounded, 
                'Ej: María Pérez',
                validator: (v) => v == null || v.isEmpty ? 'Escribe un nombre' : null,
              ),
              const SizedBox(height: 24),
              _construirSelectorRelacion(),
              const SizedBox(height: 24),
              _construirCampo(
                'Número de teléfono', 
                _telefonoCtrl, 
                Icons.phone_outlined, 
                'Ej: +34 600 000 000',
                keyboardType: TextInputType.phone,
                validator: (v) => v == null || v.isEmpty ? 'Escribe un teléfono' : null,
              ),
              const SizedBox(height: 24),
              _construirCampo(
                'Correo electrónico (Opcional)', 
                _correoCtrl, 
                Icons.email_outlined, 
                'Ej: maria@correo.com',
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 48),
              ElevatedButton(
                onPressed: _guardar,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue.shade600, 
                  minimumSize: const Size(double.infinity, 64), 
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  elevation: 0,
                ),
                child: const Text('Guardar Contacto', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
              ),
              const SizedBox(height: 16),
              TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar', style: TextStyle(color: Colors.grey, fontWeight: FontWeight.w600))),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _construirAvatarEdit() {
    ImageProvider? provider;
    if (_pickedImagePath != null) {
      provider = FileImage(File(_pickedImagePath!));
    } else if (widget.contacto?.imagenUrl != null) {
      final url = widget.contacto!.imagenUrl!;
      provider = url.startsWith('http') ? NetworkImage(url) : FileImage(File(url)) as ImageProvider;
    }

    return GestureDetector(
      onTap: _pickImage,
      child: Stack(
        children: [
          CircleAvatar(
            radius: 60, 
            backgroundColor: Colors.grey.shade100,
            backgroundImage: provider,
            child: provider == null ? Icon(Icons.person_rounded, size: 60, color: Colors.grey.shade300) : null,
          ),
          Positioned(
            bottom: 0, 
            right: 0, 
            child: Container(
              padding: const EdgeInsets.all(8), 
              decoration: BoxDecoration(color: Colors.blue.shade600, shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 3)), 
              child: const Icon(Icons.camera_alt_rounded, color: Colors.white, size: 20)
            )
          ),
        ],
      ),
    );
  }

  Widget _construirCampo(String label, TextEditingController ctrl, IconData icon, String hint, {String? Function(String?)? validator, TextInputType? keyboardType}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        const SizedBox(height: 10),
        TextFormField(
          controller: ctrl,
          validator: validator,
          keyboardType: keyboardType,
          style: const TextStyle(fontSize: 16),
          decoration: InputDecoration(
            hintText: hint,
            prefixIcon: Icon(icon, color: Colors.blue.shade300, size: 22),
            filled: true,
            fillColor: Colors.grey.shade50,
            contentPadding: const EdgeInsets.all(20),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: Colors.blue, width: 2)),
          ),
        ),
      ],
    );
  }

  Widget _construirSelectorRelacion() {
    final opciones = ['Familiar', 'Cuidador', 'Médico', 'Otro'];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Relación / Parentesco', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        const SizedBox(height: 12),
        Wrap(
          spacing: 10,
          children: opciones.map((o) {
            bool sel = _relacion == o;
            return ChoiceChip(
              label: Text(o),
              selected: sel,
              onSelected: (val) => setState(() => _relacion = o),
              selectedColor: Colors.blue.shade100,
              labelStyle: TextStyle(color: sel ? Colors.blue.shade700 : Colors.grey.shade600, fontWeight: FontWeight.bold),
              backgroundColor: Colors.grey.shade50,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              side: BorderSide(color: sel ? Colors.blue : Colors.grey.shade200),
            );
          }).toList(),
        ),
      ],
    );
  }
}
