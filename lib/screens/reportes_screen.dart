import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/reporte_mantenimiento.dart';
import '../services/firebase_service.dart';

class ReportesScreen extends StatefulWidget {
  const ReportesScreen({super.key});

  @override
  State<ReportesScreen> createState() => _ReportesScreenState();
}

class _ReportesScreenState extends State<ReportesScreen> {
  final _service = FirebaseService();
  final _formatoFecha = DateFormat('dd/MM/yyyy HH:mm');

  Color _colorEstado(EstadoReporte estado) {
    switch (estado) {
      case EstadoReporte.pendiente:
        return Colors.orange;
      case EstadoReporte.enProceso:
        return Colors.blue;
      case EstadoReporte.resuelto:
        return Colors.green;
    }
  }

  // UPDATE: cicla el estado del reporte al tocar el chip.
  Future<void> _avanzarEstado(ReporteMantenimiento r) async {
    final siguiente = switch (r.estado) {
      EstadoReporte.pendiente => EstadoReporte.enProceso,
      EstadoReporte.enProceso => EstadoReporte.resuelto,
      EstadoReporte.resuelto => EstadoReporte.resuelto,
    };
    if (siguiente != r.estado) {
      await _service.actualizarEstadoReporte(r.id, siguiente);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Reportes de mantenimiento')),
      body: StreamBuilder<List<ReporteMantenimiento>>(
        // READ
        stream: _service.obtenerReportes(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final reportes = snapshot.data!;
          if (reportes.isEmpty) {
            return const Center(child: Text('No hay reportes registrados.'));
          }
          return ListView.builder(
            itemCount: reportes.length,
            itemBuilder: (context, index) {
              final r = reportes[index];
              return Dismissible(
                key: Key(r.id),
                direction: DismissDirection.endToStart,
                background: Container(
                  color: Colors.red,
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.only(right: 20),
                  child: const Icon(Icons.delete, color: Colors.white),
                ),
                // DELETE
                onDismissed: (_) => _service.eliminarReporte(r.id),
                child: ListTile(
                  title: Text('Habitacion ${r.habitacionNumero}: ${r.descripcion}'),
                  subtitle: Text(_formatoFecha.format(r.fechaCreacion)),
                  trailing: GestureDetector(
                    onTap: () => _avanzarEstado(r),
                    child: Chip(
                      label: Text(
                        estadoReporteATexto(r.estado),
                        style: const TextStyle(color: Colors.white, fontSize: 11),
                      ),
                      backgroundColor: _colorEstado(r.estado),
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
