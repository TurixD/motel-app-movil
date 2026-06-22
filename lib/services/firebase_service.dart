import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/habitacion.dart';
import '../models/reporte_mantenimiento.dart';

/// Centraliza todas las operaciones CRUD contra Firestore.
/// Mantener esto separado de las pantallas facilita las pruebas y
/// evita repetir codigo de acceso a datos en cada Widget.
class FirebaseService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  CollectionReference get _habitaciones => _db.collection('habitaciones');
  CollectionReference get _reportes => _db.collection('reportes_mantenimiento');

  // ---------- HABITACIONES ----------

  Stream<List<Habitacion>> obtenerHabitaciones() {
    return _habitaciones.orderBy('numero').snapshots().map((snapshot) =>
        snapshot.docs.map((doc) => Habitacion.fromFirestore(doc)).toList());
  }

  Future<void> crearHabitacion(Habitacion habitacion) {
    return _habitaciones.add(habitacion.toMap());
  }

  Future<void> actualizarHabitacion(Habitacion habitacion) {
    return _habitaciones.doc(habitacion.id).update(habitacion.toMap());
  }

  Future<void> actualizarEstadoHabitacion(
      String id, EstadoHabitacion nuevoEstado) {
    return _habitaciones.doc(id).update({'estado': estadoATexto(nuevoEstado)});
  }

  Future<void> eliminarHabitacion(String id) {
    return _habitaciones.doc(id).delete();
  }

  // ---------- REPORTES DE MANTENIMIENTO ----------

  Stream<List<ReporteMantenimiento>> obtenerReportes() {
    return _reportes
        .orderBy('fechaCreacion', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => ReporteMantenimiento.fromFirestore(doc))
            .toList());
  }

  Future<void> crearReporte(ReporteMantenimiento reporte) {
    return _reportes.add(reporte.toMap());
  }

  Future<void> actualizarEstadoReporte(String id, EstadoReporte nuevoEstado) {
    return _reportes.doc(id).update({'estado': estadoReporteATexto(nuevoEstado)});
  }

  Future<void> eliminarReporte(String id) {
    return _reportes.doc(id).delete();
  }
}
