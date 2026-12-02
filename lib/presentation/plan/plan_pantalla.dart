import 'package:flutter/material.dart';

import '../../domain/entities/dia_plan.dart';
import '../../domain/entities/grupo_muscular.dart';
import '../../domain/entities/lugar.dart';
import '../../domain/use_cases/guardar_plan.dart';
import '../../domain/use_cases/observar_plan.dart';
import '../widgets/chips_gym_track.dart';
import '../widgets/estados_remotos.dart';
import 'view_models/plan_view_model.dart';

class PlanPantalla extends StatefulWidget {
  const PlanPantalla({
    super.key,
    required this.observarPlan,
    required this.guardarPlan,
  });

  final ObservarPlan observarPlan;
  final GuardarPlan guardarPlan;

  @override
  State<PlanPantalla> createState() => _PlanPantallaState();
}

class _PlanPantallaState extends State<PlanPantalla> {
  late final PlanViewModel _viewModel = PlanViewModel(
    observarPlan: widget.observarPlan,
    guardarPlan: widget.guardarPlan,
  );

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  Future<void> _guardar() async {
    final messenger = ScaffoldMessenger.of(context);
    final error = await _viewModel.guardar();
    if (!mounted) return;
    messenger.showSnackBar(SnackBar(content: Text(error ?? 'Plan guardado')));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mi plan semanal')),
      body: ListenableBuilder(
        listenable: _viewModel,
        builder: (context, _) {
          switch (_viewModel.estado) {
            case EstadoPlan.cargando:
              return const EstadoCargando();
            case EstadoPlan.error:
              return EstadoError(onReintentar: _viewModel.reintentar);
            case EstadoPlan.listo:
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: ListView.separated(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: _viewModel.dias.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 12),
                      itemBuilder: (context, i) =>
                          _FilaDia(dia: _viewModel.dias[i], viewModel: _viewModel),
                    ),
                  ),
                  SafeArea(
                    top: false,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: FilledButton(
                        onPressed: _viewModel.guardando ? null : _guardar,
                        child: const Text('Guardar plan'),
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

class _FilaDia extends StatelessWidget {
  const _FilaDia({required this.dia, required this.viewModel});

  final DiaPlan dia;
  final PlanViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final secundario = TextStyle(
      fontSize: 12,
      color: tema.colorScheme.onSurfaceVariant,
    );

    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ListTile(
            title: Text(dia.nombre, style: tema.textTheme.titleMedium),
            subtitle: Text(dia.activo ? 'Entreno' : 'Descanso'),
            trailing: Switch(
              value: dia.activo,
              onChanged: (v) => viewModel.cambiarActivo(dia.dia, v),
            ),
          ),
          if (dia.activo)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Grupo muscular', style: secundario),
                  const SizedBox(height: 4),
                  Wrap(
                    spacing: 8,
                    children: [
                      for (final g in GrupoMuscular.values)
                        ChipSeleccion(
                          texto: g.etiqueta,
                          seleccionado: dia.grupo == g,
                          onSeleccionar: () => viewModel.elegirGrupo(dia.dia, g),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text('Lugar', style: secundario),
                  const SizedBox(height: 4),
                  Wrap(
                    spacing: 8,
                    children: [
                      for (final l in Lugar.values)
                        ChipSeleccion(
                          texto: l.etiqueta,
                          seleccionado: dia.lugar == l,
                          onSeleccionar: () => viewModel.elegirLugar(dia.dia, l),
                        ),
                    ],
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
