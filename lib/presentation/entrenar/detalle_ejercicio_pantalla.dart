import 'package:flutter/material.dart';

import '../../domain/entities/ejercicio.dart';
import '../widgets/chips_gym_track.dart';

/// Solo muestra datos: no tiene ViewModel.
class DetalleEjercicioPantalla extends StatelessWidget {
  const DetalleEjercicioPantalla({super.key, required this.ejercicio});

  final Ejercicio ejercicio;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final esquema = tema.colorScheme;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        title: const Text('Detalle de ejercicio'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            clipBehavior: Clip.antiAlias,
            child: Container(
              height: 190,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    esquema.primary.withValues(alpha: 0.35),
                    esquema.secondary.withValues(alpha: 0.35),
                  ],
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.fitness_center, size: 56, color: esquema.primary),
                  const SizedBox(height: 16),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Text(
                      ejercicio.nombre.toUpperCase(),
                      textAlign: TextAlign.center,
                      style: tema.textTheme.titleMedium,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            children: [
              EtiquetaChip(ejercicio.grupo.etiqueta, destacado: true),
              EtiquetaChip(ejercicio.lugar.etiqueta),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _DatoCard(titulo: 'Series', valor: '${ejercicio.series}'),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _DatoCard(
                  titulo: 'Repeticiones',
                  valor: '${ejercicio.repeticiones}',
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _TextoCard(
            titulo: 'Descripción',
            texto: ejercicio.descripcion,
            vacio: 'Sin descripción',
          ),
          const SizedBox(height: 12),
          _TextoCard(
            titulo: 'Consejos',
            texto: ejercicio.consejos,
            vacio: 'Sin consejos',
          ),
          const SizedBox(height: 24),
          OutlinedButton(
            onPressed: () => Navigator.of(context).maybePop(),
            child: const Text('Volver'),
          ),
        ],
      ),
    );
  }
}

class _DatoCard extends StatelessWidget {
  const _DatoCard({required this.titulo, required this.valor});

  final String titulo;
  final String valor;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              titulo,
              style: TextStyle(
                fontSize: 12,
                color: tema.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              valor,
              style: tema.textTheme.titleLarge?.copyWith(
                color: tema.colorScheme.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TextoCard extends StatelessWidget {
  const _TextoCard({
    required this.titulo,
    required this.texto,
    required this.vacio,
  });

  final String titulo;
  final String texto;
  final String vacio;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Card(
      child: SizedBox(
        width: double.infinity,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(titulo, style: tema.textTheme.titleMedium),
              const SizedBox(height: 8),
              Text(
                texto.isEmpty ? vacio : texto,
                style: TextStyle(
                  fontSize: 14,
                  color: tema.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
