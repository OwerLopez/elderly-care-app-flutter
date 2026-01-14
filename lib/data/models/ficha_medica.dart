class FichaMedica {
  final String id;
  final String tipoSangre;
  final String alergias;
  final String condiciones;
  final String peso;
  final String altura;
  final String numeroSeguro;
  final String nombreSeguro;
  final String notasDoctor;

  FichaMedica({
    this.id = 'principal',
    this.tipoSangre = '',
    this.alergias = '',
    this.condiciones = '',
    this.peso = '',
    this.altura = '',
    this.numeroSeguro = '',
    this.nombreSeguro = '',
    this.notasDoctor = '',
  });

  bool get estaVacia => 
    tipoSangre.isEmpty && 
    alergias.isEmpty && 
    condiciones.isEmpty && 
    peso.isEmpty && 
    altura.isEmpty;

  Map<String, dynamic> aMapa() {
    return {
      'id': id,
      'tipoSangre': tipoSangre,
      'alergias': alergias,
      'condiciones': condiciones,
      'peso': peso,
      'altura': altura,
      'numeroSeguro': numeroSeguro,
      'nombreSeguro': nombreSeguro,
      'notasDoctor': notasDoctor,
    };
  }

  factory FichaMedica.desdeMapa(Map<String, dynamic> mapa) {
    return FichaMedica(
      id: mapa['id'] ?? 'principal',
      tipoSangre: mapa['tipoSangre'] ?? '',
      alergias: mapa['alergias'] ?? '',
      condiciones: mapa['condiciones'] ?? '',
      peso: mapa['peso'] ?? '',
      altura: mapa['altura'] ?? '',
      numeroSeguro: mapa['numeroSeguro'] ?? '',
      nombreSeguro: mapa['nombreSeguro'] ?? '',
      notasDoctor: mapa['notasDoctor'] ?? '',
    );
  }

  FichaMedica copyWith({
    String? id,
    String? tipoSangre,
    String? alergias,
    String? condiciones,
    String? peso,
    String? altura,
    String? numeroSeguro,
    String? nombreSeguro,
    String? notasDoctor,
  }) {
    return FichaMedica(
      id: id ?? this.id,
      tipoSangre: tipoSangre ?? this.tipoSangre,
      alergias: alergias ?? this.alergias,
      condiciones: condiciones ?? this.condiciones,
      peso: peso ?? this.peso,
      altura: altura ?? this.altura,
      numeroSeguro: numeroSeguro ?? this.numeroSeguro,
      nombreSeguro: nombreSeguro ?? this.nombreSeguro,
      notasDoctor: notasDoctor ?? this.notasDoctor,
    );
  }
}
