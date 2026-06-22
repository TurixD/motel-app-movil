import 'package:cloud_firestore/cloud_firestore.dart';

enum EstadoReporte { pendiente, enProceso, resuelto }

EstadoReporte estadoReporteDesdeTexto(String texto) {
  switch (texto) {
    case 'en_proceso':
      return EstadoReporte.enProceso;
    case 'resuelto':
      return EstadoReporte.resuelto;
    default:
      return EstadoReporte.pendiente;
  }
}

String estadoReporteATexto(EstadoReporte estado) {
  switch (estado) {
    case EstadoReporte.enProceso:
      return 'en_proceso';
    case EstadoReporte.resuelto:
      return 'resuelto';
    case EstadoReporte.pendiente:
      return 'pendiente';
  }
}

class ReporteMantenimiento {
  final String id;
  final String habitacionNumero;
  final String descripcion;
  final EstadoReporte estado;
  final DateTime fechaCreacion;

  ReporteMantenimiento({
    required this.id,
    required this.habitacionNumero,
    required this.descripcion,
    required this.estado,
    required this.fechaCreacion,
  });

  factory ReporteMantenimiento.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return ReporteMantenimiento(
      id: doc.id,
      habitacionNumero: data['habitacionNumero'] ?? '',
      descripcion: data['descripcion'] ?? '',
      estado: estadoReporteDesdeTexto(data['estado'] ?? 'pendiente'),
      fechaCreacion: data['fechaCreacion'] != null
          ? (data['fechaCreacion'] as Timestamp).toDate()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'habitacionNumero': habitacionNumero,
      'descripcion': descripcion,
      'estado': estadoReporteATexto(estado),
      'fechaCreacion': Timestamp.fromDate(fechaCreacion),
    };
  }
}
