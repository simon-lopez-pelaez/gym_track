import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../domain/entities/entrenador.dart';
import '../widgets/chips_gym_track.dart';

/// Dorado premium de la especificación (oscuro y claro).
Color _dorado(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark
        ? const Color(0xFFF5B301)
        : const Color(0xFFB98200);

class DetalleEntrenadorPantalla extends StatelessWidget {
  const DetalleEntrenadorPantalla({
    super.key,
    required this.entrenador,
    required this.esPremium,
  });

  final Entrenador entrenador;
  final bool esPremium;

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
                        Text(entrenador.nombre, style: tema.textTheme.titleLarge),
                        Text(entrenador.especialidad),
                        Text(
                          '$anios ${anios == 1 ? 'año' : 'años'} de experiencia',
                          style: tema.textTheme.bodySmall
                              ?.copyWith(color: esquema.onSurfaceVariant),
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
              children: [for (final s in servicios) EtiquetaChip(s)],
            ),
          ],
          const SizedBox(height: 16),
          _TarjetaContacto(entrenador: entrenador, esPremium: esPremium),
        ],
      ),
    );
  }
}

class _TarjetaContacto extends StatelessWidget {
  const _TarjetaContacto({required this.entrenador, required this.esPremium});

  final Entrenador entrenador;
  final bool esPremium;

  Future<void> _copiar(BuildContext context) async {
    await Clipboard.setData(ClipboardData(text: entrenador.telefono));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Número copiado')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Contacto', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            // Si no es premium, el dato real nunca se pinta: solo un texto oculto.
            _FilaContacto(
              icono: Icons.phone,
              texto: esPremium ? entrenador.telefono : '••• ••• ••••',
              bloqueado: !esPremium,
            ),
            const SizedBox(height: 8),
            _FilaContacto(
              icono: Icons.schedule,
              texto: esPremium ? entrenador.horario : '•••••• ••• ••••••',
              bloqueado: !esPremium,
            ),
            const SizedBox(height: 16),
            if (esPremium)
              OutlinedButton(
                onPressed: () => _copiar(context),
                child: const Text('Copiar número'),
              )
            else
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: _dorado(context),
                  foregroundColor: Colors.black,
                ),
                onPressed: () =>
                    Navigator.of(context).pushNamed('/hazte-premium'),
                child: const Text('Desbloquear con Premium'),
              ),
          ],
        ),
      ),
    );
  }
}

class _FilaContacto extends StatelessWidget {
  const _FilaContacto({
    required this.icono,
    required this.texto,
    required this.bloqueado,
  });

  final IconData icono;
  final String texto;
  final bool bloqueado;

  @override
  Widget build(BuildContext context) {
    final gris = Theme.of(context).colorScheme.onSurfaceVariant;
    return Row(
      children: [
        Icon(icono, size: 20, color: gris),
        const SizedBox(width: 12),
        Expanded(
          child: Opacity(
            opacity: bloqueado ? 0.5 : 1,
            child: Text(texto),
          ),
        ),
        if (bloqueado) Icon(Icons.lock, size: 18, color: _dorado(context)),
      ],
    );
  }
}