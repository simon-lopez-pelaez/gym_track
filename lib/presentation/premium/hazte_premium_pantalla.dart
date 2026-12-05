import 'package:flutter/material.dart';

import '../../domain/use_cases/activar_premium.dart';
import '../tema/tema_gym_track.dart';
import '../widgets/estados_remotos.dart';
import 'view_models/hazte_premium_view_model.dart';

/// Dorado premium de la especificación (oscuro y claro).
Color _dorado(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark
        ? const Color(0xFFF5B301)
        : const Color(0xFFB98200);

const _precioMensual = '\$29.900 / mes';

const _beneficios = [
  'Entrenador personal',
  'Plan de dieta',
  'Descuento de hasta 70% en planes',
  'Ofertas exclusivas',
];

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
              return _Oferta(onSuscribirme: _viewModel.suscribirme);
            case EstadoHazte.cargando:
              return const EstadoCargando();
            case EstadoHazte.error:
              return EstadoError(
                mensaje: 'No se pudo activar Premium',
                onReintentar: _viewModel.suscribirme,
              );
            case EstadoHazte.exito:
              return const _Exito();
          }
        },
      ),
    );
  }
}

class _Oferta extends StatelessWidget {
  const _Oferta({required this.onSuscribirme});

  final VoidCallback onSuscribirme;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final dorado = _dorado(context);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          color: dorado,
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                const Icon(Icons.workspace_premium, size: 56, color: Colors.black),
                const SizedBox(height: 8),
                Text(
                  'Gym Track Premium',
                  style: tema.textTheme.titleLarge
                      ?.copyWith(color: Colors.black),
                ),
                const SizedBox(height: 4),
                const Text(
                  _precioMensual,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        for (final beneficio in _beneficios)
          ListTile(
            leading: Icon(
              Icons.check_circle,
              color: TemaGymTrack.exito(context),
            ),
            title: Text(beneficio),
          ),
        const SizedBox(height: 16),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: dorado,
            foregroundColor: Colors.black,
          ),
          onPressed: onSuscribirme,
          child: const Text('Suscribirme'),
        ),
        const SizedBox(height: 12),
        Text(
          'Simulación: no se hace ningún cobro',
          textAlign: TextAlign.center,
          style: tema.textTheme.bodySmall
              ?.copyWith(color: tema.colorScheme.onSurfaceVariant),
        ),
      ],
    );
  }
}

class _Exito extends StatelessWidget {
  const _Exito();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.check_circle,
                  size: 64,
                  color: TemaGymTrack.exito(context),
                ),
                const SizedBox(height: 12),
                Text(
                  '¡Ya eres Premium!',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Continuar'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}