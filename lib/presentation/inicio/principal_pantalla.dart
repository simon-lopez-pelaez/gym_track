import 'package:flutter/material.dart';

import '../../domain/entities/usuario.dart';

class PrincipalPantalla extends StatelessWidget {
  const PrincipalPantalla({
    super.key,
    required this.usuario,
    required this.alCerrarSesion,
  });

  final Usuario usuario;
  final Future<void> Function() alCerrarSesion;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Gym Track')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Hola, ${usuario.nombre}',
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(usuario.correo),
            const SizedBox(height: 8),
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