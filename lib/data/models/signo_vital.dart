class SignoVital {
  final String id;
  final String tipo; // Presión, Oxígeno, Glucosa, etc.
  final String valor;
  final String unidad;
  final DateTime fecha;

  SignoVital({
    required this.id,
    required this.tipo,
    required this.valor,
    required this.unidad,
    required this.fecha,
  });

  Map<String, dynamic> aMapa() {
    return {
      'id': id,
      'tipo': tipo,
      'valor': valor,
      'unidad': unidad,
      'fecha': fecha.toIso8601String(),
    };
  }

  factory SignoVital.desdeMapa(Map<String, dynamic> mapa) {
    return SignoVital(
      id: mapa['id'],
      tipo: mapa['tipo'],
      valor: mapa['valor'],
      unidad: mapa['unidad'],
      fecha: DateTime.parse(mapa['fecha']),
    );
  }
}
