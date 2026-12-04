import 'package:flutter/material.dart';

import '../../domain/entities/entrenador.dart';
import '../../domain/use_cases/observar_entrenadores.dart';
import '../core/estado_pantalla.dart';
import '../widgets/estados_remotos.dart';
import 'view_models/entrenadores_view_model.dart';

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
  const _TarjetaEntrenador({required this.entrenador});

  final Entrenador entrenador;

  @override
  Widget build(BuildContext context) {
    final esquema = Theme.of(context).colorScheme;
    final anios = entrenador.anios;

    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 8,
        ),
        leading: CircleAvatar(
          backgroundColor: esquema.primary,
          foregroundColor: esquema.onPrimary,
          child: Text(
            entrenador.nombre.isEmpty ? '?' : entrenador.nombre[0].toUpperCase(),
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
          ],
        ),
      ),
    );
  }
}