import 'package:flutter/material.dart';

import '../../domain/use_cases/activar_premium.dart';
import '../widgets/estados_remotos.dart';
import 'view_models/hazte_premium_view_model.dart';

class HaztePremiumPantalla extends StatefulWidget {
  const HaztePremiumPantalla({super.key, required this.activarPremium});

  final ActivarPremium activarPremium;

  @override
  State<HaztePremiumPantalla> createState() => _HaztePremiumPantallaState();
}

class _HaztePremiumPantallaState extends State<HaztePremiumPantalla> {
  late final HaztePremiumViewModel _viewModel =
      HaztePremiumViewModel(activarPremium: widget.activarPremium);

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Hazte Premium')),
      body: ListenableBuilder(
        listenable: _viewModel,
        builder: (context, _) {
          switch (_viewModel.estado) {
            case EstadoHazte.inicial:
              return const Center(child: Text('Oferta Premium'));
            case EstadoHazte.cargando:
              return const EstadoCargando();
            case EstadoHazte.error:
              return EstadoError(
                mensaje: 'No se pudo activar Premium',
                onReintentar: _viewModel.suscribirme,
              );
            case EstadoHazte.exito:
              return const Center(child: Text('¡Ya eres Premium!'));
          }
        },
      ),
    );
  }
}
