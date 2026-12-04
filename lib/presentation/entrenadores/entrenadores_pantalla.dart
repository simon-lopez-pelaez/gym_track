import 'package:flutter/material.dart';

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
                  final entrenador = _viewModel.entrenadores[index];
                  return Card(
                    child: ListTile(
                      title: Text(entrenador.nombre),
                      subtitle: Text(entrenador.especialidad),
                    ),
                  );
                },
              );
          }
        },
      ),
    );
  }
}