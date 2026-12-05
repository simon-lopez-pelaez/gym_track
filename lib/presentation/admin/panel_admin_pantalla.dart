import 'package:flutter/material.dart';

/// Pantalla 13. Cada acceso recibe la pantalla que abre; si es null,
/// se muestra como "Próximamente".
class PanelAdminPantalla extends StatelessWidget {
  const PanelAdminPantalla({
    super.key,
    required this.ejercicios,
    this.entrenadores,
    this.ofertas,
  });

  final Widget Function() ejercicios;
  final Widget Function()? entrenadores;
  final Widget Function()? ofertas;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Administración')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _acceso(
            context,
            icono: Icons.fitness_center,
            titulo: 'Ejercicios',
            detalle: 'Gestiona movimientos y series',
            pantalla: ejercicios,
          ),
          const SizedBox(height: 12),
          _acceso(
            context,
            icono: Icons.person,
            titulo: 'Entrenadores',
            detalle: 'Perfiles y contactos',
            pantalla: entrenadores,
          ),
          const SizedBox(height: 12),
          _acceso(
            context,
            icono: Icons.local_offer,
            titulo: 'Ofertas',
            detalle: 'Promociones y productos',
            pantalla: ofertas,
          ),
        ],
      ),
    );
  }

  Widget _acceso(
    BuildContext context, {
    required IconData icono,
    required String titulo,
    required String detalle,
    required Widget Function()? pantalla,
  }) {
    final disponible = pantalla != null;
    return Card(
      child: ListTile(
        leading: Icon(icono, color: Theme.of(context).colorScheme.primary),
        title: Text(titulo),
        subtitle: Text(disponible ? detalle : 'Próximamente'),
        trailing: disponible ? const Icon(Icons.chevron_right) : null,
        enabled: disponible,
        onTap: disponible
            ? () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => pantalla()),
                )
            : null,
      ),
    );
  }
}