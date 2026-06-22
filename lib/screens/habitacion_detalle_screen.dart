import 'package:flutter/material.dart';
import '../models/habitacion.dart';
import '../models/reporte_mantenimiento.dart';
import '../services/firebase_service.dart';

class HabitacionDetalleScreen extends StatefulWidget {
  final Habitacion habitacion;
  const HabitacionDetalleScreen({super.key, required this.habitacion});

  @override
  State<HabitacionDetalleScreen> createState() =>
      _HabitacionDetalleScreenState();
}

class _HabitacionDetalleScreenState extends State<HabitacionDetalleScreen> {
  final _service = FirebaseService();
  late EstadoHabitacion _estadoSeleccionado;
  final _observacionesController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _estadoSeleccionado = widget.habitacion.estado;
    _observacionesController.text = widget.habitacion.observaciones;
  }

  // UPDATE: guarda el nuevo estado/observaciones de la habitacion.
  Future<void> _guardarCambios() async {
    final actualizada = widget.habitacion.copyWith(
      estado: _estadoSeleccionado,
      observaciones: _observacionesController.text,
    );
    await _service.actualizarHabitacion(actualizada);
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Habitacion actualizada')));
  }

  // CREATE: genera un reporte de mantenimiento desde el detalle de la habitacion.
  Future<void> _generarReporte() async {
    final controller = TextEditingController();
    final descripcion = await showDialog<String>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Nuevo reporte de mantenimiento'),
        content: TextField(
          controller: controller,
          maxLines: 3,
          decoration: const InputDecoration(labelText: 'Describe la falla'),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
          ElevatedButton(
              onPressed: () => Navigator.pop(context, controller.text),
              child: const Text('Generar')),
        ],
      ),
    );

    if (descripcion != null && descripcion.trim().isNotEmpty) {
      await _service.crearReporte(ReporteMantenimiento(
        id: '',
        habitacionNumero: widget.habitacion.numero,
        descripcion: descripcion.trim(),
        estado: EstadoReporte.pendiente,
        fechaCreacion: DateTime.now(),
      ));
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Reporte de mantenimiento generado')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Habitacion ${widget.habitacion.numero}')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Estado actual', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            DropdownButton<EstadoHabitacion>(
              value: _estadoSeleccionado,
              isExpanded: true,
              items: EstadoHabitacion.values
                  .map((e) => DropdownMenuItem(
                      value: e, child: Text(estadoATexto(e))))
                  .toList(),
              onChanged: (valor) {
                if (valor != null) setState(() => _estadoSeleccionado = valor);
              },
            ),
            const SizedBox(height: 16),
            const Text('Observaciones', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            TextField(
              controller: _observacionesController,
              maxLines: 3,
              decoration: const InputDecoration(border: OutlineInputBorder()),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _guardarCambios,
              icon: const Icon(Icons.save),
              label: const Text('Guardar cambios'),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: _generarReporte,
              icon: const Icon(Icons.report_problem),
              label: const Text('Generar reporte de mantenimiento'),
            ),
          ],
        ),
      ),
    );
  }
}
