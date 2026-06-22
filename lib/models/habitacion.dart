import 'package:cloud_firestore/cloud_firestore.dart';

/// Estados posibles de una habitacion dentro del motel.
enum EstadoHabitacion { disponible, ocupada, limpieza }

EstadoHabitacion estadoDesdeTexto(String texto) {
  switch (texto) {
    case 'ocupada':
      return EstadoHabitacion.ocupada;
    case 'limpieza':
      return EstadoHabitacion.limpieza;
    default:
      return EstadoHabitacion.disponible;
  }
}

String estadoATexto(EstadoHabitacion estado) {
  switch (estado) {
    case EstadoHabitacion.ocupada:
      return 'ocupada';
    case EstadoHabitacion.limpieza:
      return 'limpieza';
    case EstadoHabitacion.disponible:
      return 'disponible';
  }
}

class Habitacion {
  final String id;
  final String numero;
  final EstadoHabitacion estado;
  final String observaciones;
  final DateTime? ultimaLimpieza;

  Habitacion({
    required this.id,
    required this.numero,
    required this.estado,
    this.observaciones = '',
    this.ultimaLimpieza,
  });

  factory Habitacion.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Habitacion(
      id: doc.id,
      numero: data['numero'] ?? '',
      estado: estadoDesdeTexto(data['estado'] ?? 'disponible'),
      observaciones: data['observaciones'] ?? '',
      ultimaLimpieza: data['ultimaLimpieza'] != null
          ? (data['ultimaLimpieza'] as Timestamp).toDate()
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'numero': numero,
      'estado': estadoATexto(estado),
      'observaciones': observaciones,
      'ultimaLimpieza': ultimaLimpieza != null
          ? Timestamp.fromDate(ultimaLimpieza!)
          : null,
    };
  }

  Habitacion copyWith({
    String? numero,
    EstadoHabitacion? estado,
    String? observaciones,
    DateTime? ultimaLimpieza,
  }) {
    return Habitacion(
      id: id,
      numero: numero ?? this.numero,
      estado: estado ?? this.estado,
      observaciones: observaciones ?? this.observaciones,
      ultimaLimpieza: ultimaLimpieza ?? this.ultimaLimpieza,
    );
  }
}
