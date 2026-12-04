import 'package:flutter/material.dart';

import '../../domain/entities/entrenador.dart';
import '../../domain/use_cases/observar_entrenadores.dart';
import '../core/estado_pantalla.dart';
import '../widgets/chips_gym_track.dart';
import '../widgets/estados_remotos.dart';
import 'detalle_entrenador_pantalla.dart';
import 'view_models/entrenadores_view_model.dart';

Color _dorado(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark
        ? const Color(0xFFF5B301)
        : const Color(0xFFB98200);

class EntrenadoresPantalla extends StatefulWidget {
  const EntrenadoresPantalla({
    super.key,
    required this.observarEntrenadores,
    this.esPremium = false,
  });

  final ObservarEntrenadores observarEntrenadores;
  final bool esPremium;

  @override
  State<EntrenadoresPantalla> createState() => _EntrenadoresPantallaState();
}

class _EntrenadoresPantallaState extends State<EntrenadoresPantalla> {
  late final EntrenadoresViewModel _viewModel = EntrenadoresViewModel(
    observarEntrenadores: widget.observarEntrenadores,
    esPremium: widget.esPremium,
  );

  @override
  void didUpdateWidget(covariant EntrenadoresPantalla oldWidget) {
    super.didUpdateWidget(oldWidget);
    _viewModel.actualizarPremium(widget.esPremium);
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Entrenadores')),
      body: ListenableBuilder(
        listenable: _viewModel,
        builder: (context, _) {
          switch (_viewModel.estado) {
            case EstadoPantalla.cargando:
              return const EstadoCargando();
            case EstadoPantalla.error:
              return EstadoError(onReintentar: _viewModel.reintentar);
            case EstadoPantalla.vacio:
              return const EstadoVacio(
                mensaje: 'Aún no hay entrenadores disponibles',
              );
            case EstadoPantalla.datos:
              return ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: _viewModel.entrenadores.length,
                separatorBuilder: (context, index) =>
                    const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  return _TarjetaEntrenador(
                    entrenador: _viewModel.entrenadores[index],
                    esPremium: _viewModel.esPremium,
                  );
                },
              );
          }
        },
      ),
    );
  }
}

class _TarjetaEntrenador extends StatelessWidget {
  const _TarjetaEntrenador({
    required this.entrenador,
    required this.esPremium,
  });

  final Entrenador entrenador;
  final bool esPremium;

  @override
  Widget build(BuildContext context) {
    final esquema = Theme.of(context).colorScheme;
    final dorado = _dorado(context);
    final anios = entrenador.anios;
    final servicios = <String>[
      if (entrenador.incluyeRutina) 'Rutina personal',
      if (entrenador.incluyeDieta) 'Dieta personal',
    ];

    Widget avatar = CircleAvatar(
      backgroundColor: esquema.primary,
      foregroundColor: esquema.onPrimary,
      child: Text(
        entrenador.nombre.isEmpty ? '?' : entrenador.nombre[0].toUpperCase(),
      ),
    );
    if (!esPremium) {
      avatar = Badge(
        backgroundColor: dorado,
        label: const Icon(Icons.lock, size: 10, color: Colors.black87),
        child: avatar,
      );
    }

    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 8,
        ),
        leading: avatar,
        trailing: const Icon(Icons.chevron_right),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => DetalleEntrenadorPantalla(
              entrenador: entrenador,
              esPremium: esPremium,
            ),
          ),
        ),
        title: Text(
          entrenador.nombre,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(entrenador.especialidad),
            Text(
              '$anios ${anios == 1 ? 'año' : 'años'} de experiencia',
              style: TextStyle(fontSize: 12, color: esquema.onSurfaceVariant),
            ),
            if (servicios.isNotEmpty) ...[
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [for (final s in servicios) EtiquetaChip(s)],
              ),
            ],
            if (!esPremium) ...[
              const SizedBox(height: 8),
              Text(
                'Contacto Premium',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: dorado,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}