import 'package:flutter/material.dart';
import '../models/habitacion.dart';
import '../services/firebase_service.dart';
import 'habitacion_detalle_screen.dart';

class HabitacionesScreen extends StatefulWidget {
  const HabitacionesScreen({super.key});

  @override
  State<HabitacionesScreen> createState() => _HabitacionesScreenState();
}

class _HabitacionesScreenState extends State<HabitacionesScreen> {
  final _service = FirebaseService();

  Color _colorEstado(EstadoHabitacion estado) {
    switch (estado) {
      case EstadoHabitacion.disponible:
        return Colors.green;
      case EstadoHabitacion.ocupada:
        return Colors.red;
      case EstadoHabitacion.limpieza:
        return Colors.orange;
    }
  }

  // CREATE: agrega una habitacion nueva via un dialogo simple.
  Future<void> _agregarHabitacion() async {
    final controller = TextEditingController();
    final numero = await showDialog<String>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Nueva habitacion'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(labelText: 'Numero de habitacion'),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
          ElevatedButton(
              onPressed: () => Navigator.pop(context, controller.text),
              child: const Text('Agregar')),
        ],
      ),
    );

    if (numero != null && numero.trim().isNotEmpty) {
      await _service.crearHabitacion(Habitacion(
        id: '',
        numero: numero.trim(),
        estado: EstadoHabitacion.disponible,
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Habitaciones')),
      body: StreamBuilder<List<Habitacion>>(
        // READ: escucha la coleccion en tiempo real.
        stream: _service.obtenerHabitaciones(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final habitaciones = snapshot.data!;
          if (habitaciones.isEmpty) {
            return const Center(
                child: Text('No hay habitaciones registradas todavia.'));
          }
          return ListView.builder(
            itemCount: habitaciones.length,
            itemBuilder: (context, index) {
              final h = habitaciones[index];
              return Dismissible(
                key: Key(h.id),
                direction: DismissDirection.endToStart,
                background: Container(
                  color: Colors.red,
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.only(right: 20),
                  child: const Icon(Icons.delete, color: Colors.white),
                ),
                // DELETE: deslizar para eliminar.
                onDismissed: (_) => _service.eliminarHabitacion(h.id),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: _colorEstado(h.estado),
                    child: Text(h.numero, style: const TextStyle(color: Colors.white, fontSize: 12)),
                  ),
                  title: Text('Habitacion ${h.numero}'),
                  subtitle: Text(estadoATexto(h.estado)),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => HabitacionDetalleScreen(habitacion: h),
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _agregarHabitacion,
        child: const Icon(Icons.add),
      ),
    );
  }
}
