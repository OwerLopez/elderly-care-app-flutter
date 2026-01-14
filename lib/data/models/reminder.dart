import 'package:flutter/material.dart';

enum TipoRecordatorio {
  medicacion,
  cita,
  signosVitales,
  actividad
}

enum EstadoRecordatorio {
  pendiente,
  confirmado,
  pospuesto,
  omitido
}

class Recordatorio {
  final String id;
  final String titulo;
  final String descripcion;
  final String instruccion;
  final TimeOfDay hora;
  final TipoRecordatorio tipo;
  final EstadoRecordatorio estado;
  final DateTime fecha;
  
  // Gestión de Inventario (NIVEL 3)
  final int stockActual;
  final int dosis;
  final bool avisarBajoStock;
  final int umbralAviso;
  final bool esRecurrente;

  Recordatorio({
    required this.id,
    required this.titulo,
    required this.descripcion,
    this.instruccion = '',
    required this.hora,
    required this.tipo,
    this.estado = EstadoRecordatorio.pendiente,
    required this.fecha,
    this.stockActual = 0,
    this.dosis = 1,
    this.avisarBajoStock = false,
    this.umbralAviso = 5,
    this.esRecurrente = false,
  });

  bool get estaVencido {
    if (estado == EstadoRecordatorio.confirmado) return false;
    final ahora = DateTime.now();
    final fechaHoraRecordatorio = DateTime(fecha.year, fecha.month, fecha.day, hora.hour, hora.minute);
    return ahora.isAfter(fechaHoraRecordatorio.add(const Duration(minutes: 1)));
  }

  Recordatorio copyWith({
    String? id,
    String? titulo,
    String? descripcion,
    String? instruccion,
    TimeOfDay? hora,
    TipoRecordatorio? tipo,
    EstadoRecordatorio? estado,
    DateTime? fecha,
    int? stockActual,
    int? dosis,
    bool? avisarBajoStock,
    int? umbralAviso,
    bool? esRecurrente,
  }) {
    return Recordatorio(
      id: id ?? this.id,
      titulo: titulo ?? this.titulo,
      descripcion: descripcion ?? this.descripcion,
      instruccion: instruccion ?? this.instruccion,
      hora: hora ?? this.hora,
      tipo: tipo ?? this.tipo,
      estado: estado ?? this.estado,
      fecha: fecha ?? this.fecha,
      stockActual: stockActual ?? this.stockActual,
      dosis: dosis ?? this.dosis,
      avisarBajoStock: avisarBajoStock ?? this.avisarBajoStock,
      umbralAviso: umbralAviso ?? this.umbralAviso,
      esRecurrente: esRecurrente ?? this.esRecurrente,
    );
  }

  Map<String, dynamic> aMapa() {
    return {
      'id': id,
      'titulo': titulo,
      'descripcion': descripcion,
      'instruccion': instruccion,
      'hora_h': hora.hour,
      'hora_m': hora.minute,
      'tipo': tipo.index,
      'estado': estado.index,
      'fecha': fecha.toIso8601String(),
      'stockActual': stockActual,
      'dosis': dosis,
      'avisarBajoStock': avisarBajoStock ? 1 : 0,
      'umbralAviso': umbralAviso,
      'esRecurrente': esRecurrente ? 1 : 0,
    };
  }

  factory Recordatorio.desdeMapa(Map<String, dynamic> mapa) {
    return Recordatorio(
      id: mapa['id'],
      titulo: mapa['titulo'],
      descripcion: mapa['descripcion'],
      instruccion: mapa['instruccion'] ?? '',
      hora: TimeOfDay(hour: mapa['hora_h'], minute: mapa['hora_m']),
      tipo: TipoRecordatorio.values[mapa['tipo']],
      estado: EstadoRecordatorio.values[mapa['estado']],
      fecha: DateTime.parse(mapa['fecha']),
      stockActual: mapa['stockActual'] ?? 0,
      dosis: mapa['dosis'] ?? 1,
      avisarBajoStock: (mapa['avisarBajoStock'] ?? 0) == 1,
      umbralAviso: mapa['umbralAviso'] ?? 5,
      esRecurrente: (mapa['esRecurrente'] ?? 0) == 1,
    );
  }
}
