import 'package:flutter/material.dart';

/// Menú principal con la barra inferior. Las pantallas de cada pestaña
/// llegan ya construidas desde main.dart.
class PrincipalPantalla extends StatefulWidget {
  const PrincipalPantalla({
    super.key,
    required this.inicio,
    required this.entrenar,
    required this.premium,
    required this.perfil,
    this.admin,
  });

  final Widget inicio;
  final Widget entrenar;
  final Widget premium;
  final Widget perfil;

  /// Solo se envía cuando el usuario es administrador.
  final Widget? admin;

  @override
  State<PrincipalPantalla> createState() => _PrincipalPantallaState();
}

class _PrincipalPantallaState extends State<PrincipalPantalla> {
  int _indice = 0;

  @override
  Widget build(BuildContext context) {
    final admin = widget.admin;
    final paginas = [
      widget.inicio,
      widget.entrenar,
      widget.premium,
      widget.perfil,
      if (admin != null) admin,
    ];
    final destinos = [
      const NavigationDestination(icon: Icon(Icons.home), label: 'Inicio'),
      const NavigationDestination(
        icon: Icon(Icons.fitness_center),
        label: 'Entrenar',
      ),
      const NavigationDestination(
        icon: Icon(Icons.workspace_premium),
        label: 'Premium',
      ),
      const NavigationDestination(icon: Icon(Icons.person), label: 'Perfil'),
      if (admin != null)
        const NavigationDestination(
          icon: Icon(Icons.admin_panel_settings),
          label: 'Admin',
        ),
    ];
    // Si la pestaña elegida deja de existir (por ejemplo, se quita el rol
    // de admin), se vuelve a Inicio.
    final indice = _indice < paginas.length ? _indice : 0;

    return Scaffold(
      body: IndexedStack(index: indice, children: paginas),
      bottomNavigationBar: NavigationBar(
        selectedIndex: indice,
        onDestinationSelected: (i) => setState(() => _indice = i),
        destinations: destinos,
      ),
    );
  }
}