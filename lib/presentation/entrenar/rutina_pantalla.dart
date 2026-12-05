import 'package:flutter/material.dart';

import '../../domain/use_cases/observar_ejercicios.dart';
import '../../domain/use_cases/observar_entrenamientos.dart';
import '../../domain/use_cases/observar_plan.dart';
import '../../domain/use_cases/registrar_entrenamiento.dart';
import '../tema/tema_gym_track.dart';
import '../widgets/chips_gym_track.dart';
import '../widgets/estados_remotos.dart';
import 'detalle_ejercicio_pantalla.dart';
import 'view_models/rutina_view_model.dart';

class RutinaPantalla extends StatefulWidget {
  const RutinaPantalla({
    super.key,
    required this.observarEjercicios,
    required this.observarPlan,
    this.observarEntrenamientos,
    this.registrarEntrenamiento,
    this.alConfigurarPlan,
  });

  final ObservarEjercicios observarEjercicios;
  final ObservarPlan observarPlan;

  /// Si se envían, el botón guarda el entrenamiento y recuerda que ya se hizo.
  final ObservarEntrenamientos? observarEntrenamientos;
  final RegistrarEntrenamiento? registrarEntrenamiento;

  /// Qué hacer al pulsar "Configurar plan". Si es null se usa la ruta '/plan'.
  final VoidCallback? alConfigurarPlan;

  @override
  State<RutinaPantalla> createState() => _RutinaPantallaState();
}

class _RutinaPantallaState extends State<RutinaPantalla> {
  late final RutinaViewModel _viewModel = RutinaViewModel(
    observarEjercicios: widget.observarEjercicios,
    observarPlan: widget.observarPlan,
    observarEntrenamientos: widget.observarEntrenamientos,
    registrarEntrenamiento: widget.registrarEntrenamiento,
  );

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  Future<void> _marcarCompletada() async {
    final guardado = await _viewModel.marcarCompletada();
    if (!mounted) return;
    final mensaje = guardado
        ? 'Entrenamiento completado'
        : (_viewModel.errorAccion ?? 'No se pudo guardar el entrenamiento');
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(mensaje)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Rutina de hoy')),
      body: ListenableBuilder(
        listenable: _viewModel,
        builder: (context, _) {
          switch (_viewModel.estado) {
            case EstadoRutina.cargando:
              return const EstadoCargando();
            case EstadoRutina.error:
              return EstadoError(onReintentar: _viewModel.reintentar);
            case EstadoRutina.sinPlan:
              return EstadoVacio(
                icono: Icons.fitness_center,
                mensaje: 'Configura tu plan semanal',
                textoAccion: 'Configurar plan',
                onAccion: widget.alConfigurarPlan ??
                    () => Navigator.of(context).pushNamed('/plan'),
              );
            case EstadoRutina.descanso:
              return const EstadoVacio(
                icono: Icons.fitness_center,
                mensaje: 'Hoy es día de descanso',
              );
            case EstadoRutina.sinEjercicios:
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _Cabecera(viewModel: _viewModel),
                  const Expanded(
                    child: EstadoVacio(
                      icono: Icons.fitness_center,
                      mensaje: 'No hay ejercicios para este grupo y lugar',
                    ),
                  ),
                ],
              );
            case EstadoRutina.conEjercicios:
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _Cabecera(viewModel: _viewModel),
                  Expanded(
                    child: ListView.separated(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: _viewModel.ejercicios.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 12),
                      itemBuilder: (context, i) {
                        final ejercicio = _viewModel.ejercicios[i];
                        return Card(
                          child: ListTile(
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 8,
                            ),
                            leading: Icon(
                              Icons.fitness_center,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                            title: Text(
                              ejercicio.nombre,
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            subtitle: Text(ejercicio.resumen),
                            trailing: const Icon(Icons.chevron_right),
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => DetalleEjercicioPantalla(
                                  ejercicio: ejercicio,
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  SafeArea(
                    top: false,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: TemaGymTrack.exito(context),
                        ),
                        onPressed: _viewModel.puedeCompletar
                            ? _marcarCompletada
                            : null,
                        child: Text(
                          _viewModel.completadaHoy
                              ? 'Completada hoy'
                              : 'Marcar como completada',
                        ),
                      ),
                    ),
                  ),
                ],
              );
          }
        },
      ),
    );
  }
}

class _Cabecera extends StatelessWidget {
  const _Cabecera({required this.viewModel});

  final RutinaViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      child: Wrap(
        spacing: 8,
        runSpacing: 4,
        children: [
          EtiquetaChip(viewModel.nombreDia, destacado: true),
          if (viewModel.grupo != null) EtiquetaChip(viewModel.grupo!.etiqueta),
          if (viewModel.lugar != null) EtiquetaChip(viewModel.lugar!.etiqueta),
        ],
      ),
    );
  }
}