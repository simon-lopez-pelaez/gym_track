import 'package:flutter/material.dart';

import '../../domain/entities/entrenador.dart';

class DetalleEntrenadorPantalla extends StatelessWidget {
  const DetalleEntrenadorPantalla({
    super.key,
    required this.entrenador,
  });

  final Entrenador entrenador;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final esquema = tema.colorScheme;
    final anios = entrenador.anios;

    return Scaffold(
      appBar: AppBar(title: const Text('Entrenador')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 32,
                    backgroundColor: esquema.primary,
                    foregroundColor: esquema.onPrimary,
                    child: Text(
                      entrenador.nombre.isEmpty
                          ? '?'
                          : entrenador.nombre[0].toUpperCase(),
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          entrenador.nombre,
                          style: tema.textTheme.titleLarge,
                        ),
                        Text(entrenador.especialidad),
                        Text(
                          '$anios ${anios == 1 ? 'año' : 'años'} de experiencia',
                          style: tema.textTheme.bodySmall?.copyWith(
                            color: esquema.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(entrenador.descripcion),
        ],
      ),
    );
  }
}