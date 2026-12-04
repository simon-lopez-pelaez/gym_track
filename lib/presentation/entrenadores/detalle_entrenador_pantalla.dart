import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../domain/entities/entrenador.dart';
import '../widgets/chips_gym_track.dart';

class DetalleEntrenadorPantalla extends StatelessWidget {
  const DetalleEntrenadorPantalla({
    super.key,
    required this.entrenador,
  });

  final Entrenador entrenador;

  Future<void> _copiar(BuildContext context) async {
    await Clipboard.setData(
      ClipboardData(text: entrenador.telefono),
    );

    if (!context.mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Número copiado')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final esquema = tema.colorScheme;
    final anios = entrenador.anios;

    final servicios = <String>[
      if (entrenador.incluyeRutina) 'Rutina personal',
      if (entrenador.incluyeDieta) 'Dieta personal',
    ];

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

          if (servicios.isNotEmpty) ...[
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                for (final servicio in servicios)
                  EtiquetaChip(servicio),
              ],
            ),
          ],

          const SizedBox(height: 16),
          _TarjetaContacto(
            entrenador: entrenador,
            onCopiar: () => _copiar(context),
          ),
        ],
      ),
    );
  }
}

class _TarjetaContacto extends StatelessWidget {
  const _TarjetaContacto({
    required this.entrenador,
    required this.onCopiar,
  });

  final Entrenador entrenador;
  final VoidCallback onCopiar;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Contacto',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                const Icon(Icons.phone, size: 20),
                const SizedBox(width: 12),
                Expanded(child: Text(entrenador.telefono)),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.schedule, size: 20),
                const SizedBox(width: 12),
                Expanded(child: Text(entrenador.horario)),
              ],
            ),
            const SizedBox(height: 16),
            OutlinedButton(
              onPressed: onCopiar,
              child: const Text('Copiar número'),
            ),
          ],
        ),
      ),
    );
  }
}