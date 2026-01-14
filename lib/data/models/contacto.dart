class Contacto {
  final String id;
  final String nombre;
  final String relacion;
  final String telefono;
  final String? correo;
  final String? imagenUrl;

  Contacto({
    required this.id,
    required this.nombre,
    required this.relacion,
    required this.telefono,
    this.correo,
    this.imagenUrl,
  });

  Map<String, dynamic> aMapa() {
    return {
      'id': id,
      'nombre': nombre,
      'relacion': relacion,
      'telefono': telefono,
      'correo': correo,
      'imagen_url': imagenUrl,
    };
  }

  factory Contacto.desdeMapa(Map<String, dynamic> mapa) {
    return Contacto(
      id: mapa['id'],
      nombre: mapa['nombre'],
      relacion: mapa['relacion'],
      telefono: mapa['telefono'],
      correo: mapa['correo'],
      imagenUrl: mapa['imagen_url'],
    );
  }
}
