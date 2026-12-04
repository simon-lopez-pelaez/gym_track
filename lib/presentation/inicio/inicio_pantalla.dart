import 'package:flutter/material.dart';

import '../../domain/entities/usuario.dart';

class InicioPantalla extends StatelessWidget {
  const InicioPantalla({super.key, required this.usuario});

  final Usuario usuario;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final inicial =
        usuario.nombre.isEmpty ? '?' : usuario.nombre[0].toUpperCase();
    return Scaffold(
      appBar: AppBar(title: const Text('Gym Track')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              CircleAvatar(radius: 24, child: Text(inicial)),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Hola, ${usuario.nombre}',
                  style: tema.textTheme.titleLarge,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            children: [
              Chip(label: Text(usuario.rol.etiqueta)),
              Chip(label: Text(usuario.premium ? 'Premium' : 'Normal')),
            ],
          ),
          const SizedBox(height: 16),
          const Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'Aquí irán el clima, tu rutina de hoy y las ofertas destacadas.',
              ),
            ),
          ),
        ],
      ),
    );
  }
}