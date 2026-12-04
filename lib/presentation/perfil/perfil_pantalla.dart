import 'package:flutter/material.dart';

import '../../domain/entities/usuario.dart';

class PerfilPantalla extends StatelessWidget {
  const PerfilPantalla({
    super.key,
    required this.usuario,
    required this.alCerrarSesion,
  });

  final Usuario usuario;
  final Future<void> Function() alCerrarSesion;

  @override
  Widget build(BuildContext context) {
    final inicial =
        usuario.nombre.isEmpty ? '?' : usuario.nombre[0].toUpperCase();
    return Scaffold(
      appBar: AppBar(title: const Text('Perfil')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              child: ListTile(
                leading: CircleAvatar(child: Text(inicial)),
                title: Text(usuario.nombre),
                subtitle: Text(usuario.correo),
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              children: [
                Chip(label: Text(usuario.rol.etiqueta)),
                Chip(label: Text(usuario.premium ? 'Premium' : 'Normal')),
              ],
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: alCerrarSesion,
                child: const Text('Cerrar sesión'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}