import 'package:flutter/material.dart';

import '../../domain/use_cases/activar_premium.dart';
import '../theme/colores_gym.dart';
import 'view_models/hazte_premium_view_model.dart';

class HaztePremiumPantalla extends StatefulWidget {
  const HaztePremiumPantalla({
    super.key,
    required this.activarPremium,
    required this.esPremium,
  });

  final ActivarPremium activarPremium;

  /// Si ya es premium se muestra "Ya eres Premium" en lugar del botón.
  final bool esPremium;

  @override
  State<HaztePremiumPantalla> createState() => _HaztePremiumPantallaState();
}

class _HaztePremiumPantallaState extends State<HaztePremiumPantalla> {
  late final HaztePremiumViewModel _vm =
      HaztePremiumViewModel(widget.activarPremium);

  @override
  void dispose() {
    _vm.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Premium')),
      body: ListenableBuilder(
        listenable: _vm,
        builder: (context, _) {
          if (widget.esPremium || _vm.exito) return _exito(context);
          return _oferta(context);
        },
      ),
    );
  }

  Widget _cabecera(BuildContext context, String titulo, String subtitulo) {
    final dorado = ColoresGym.premiumDe(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: dorado.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: dorado),
      ),
      child: Column(
        children: [
          Icon(Icons.workspace_premium, size: 56, color: dorado),
          const SizedBox(height: 8),
          Text(
            titulo,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: dorado,
            ),
          ),
          const SizedBox(height: 4),
          Text(subtitulo, style: Theme.of(context).textTheme.titleMedium),
        ],
      ),
    );
  }

  Widget _oferta(BuildContext context) {
    final tema = Theme.of(context);
    final dorado = ColoresGym.premiumDe(context);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _cabecera(
          context,
          'Gym Track Premium',
          HaztePremiumViewModel.precioMensual,
        ),
        const SizedBox(height: 16),
        for (final beneficio in HaztePremiumViewModel.beneficios)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              children: [
                Icon(Icons.check_circle, color: ColoresGym.exitoDe(context)),
                const SizedBox(width: 12),
                Expanded(child: Text(beneficio)),
              ],
            ),
          ),
        if (_vm.error != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              _vm.error!,
              style: TextStyle(color: tema.colorScheme.error),
            ),
          ),
        const SizedBox(height: 24),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: dorado,
            foregroundColor: Colors.black87,
          ),
          onPressed: _vm.activando ? null : _vm.suscribir,
          child: _vm.activando
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('Suscribirme'),
        ),
        const SizedBox(height: 8),
        Text(
          'Simulación: no se hace ningún cobro',
          textAlign: TextAlign.center,
          style: tema.textTheme.bodySmall,
        ),
      ],
    );
  }

  Widget _exito(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _cabecera(
          context,
          '¡Ya eres Premium!',
          'Disfruta de tus beneficios',
        ),
        const SizedBox(height: 16),
        for (final beneficio in HaztePremiumViewModel.beneficios)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              children: [
                Icon(Icons.check_circle, color: ColoresGym.exitoDe(context)),
                const SizedBox(width: 12),
                Expanded(child: Text(beneficio)),
              ],
            ),
          ),
      ],
    );
  }
}