import 'package:flutter/material.dart';
import 'habitaciones_screen.dart';
import 'reportes_screen.dart';
import 'perfil_screen.dart';

/// Pantalla principal: contiene el bottom navigation bar descrito en la
/// etapa 2 (habitaciones, reportes, perfil) para moverse rapido entre
/// secciones sin perder el lugar.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _indiceActual = 0;

  final List<Widget> _pantallas = const [
    HabitacionesScreen(),
    ReportesScreen(),
    PerfilScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pantallas[_indiceActual],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _indiceActual,
        onTap: (i) => setState(() => _indiceActual = i),
        items: const [
          BottomNavigationBarItem(
              icon: Icon(Icons.bed), label: 'Habitaciones'),
          BottomNavigationBarItem(
              icon: Icon(Icons.build), label: 'Reportes'),
          BottomNavigationBarItem(
              icon: Icon(Icons.person), label: 'Perfil'),
        ],
      ),
    );
  }
}
