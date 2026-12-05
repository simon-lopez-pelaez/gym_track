import 'package:flutter/foundation.dart';

import '../../../domain/use_cases/activar_premium.dart';

enum EstadoHazte { inicial, cargando, exito, error }

class HaztePremiumViewModel extends ChangeNotifier {
  HaztePremiumViewModel({required ActivarPremium activarPremium})
      : _activarPremium = activarPremium;

  final ActivarPremium _activarPremium;

  EstadoHazte _estado = EstadoHazte.inicial;
  bool _cerrado = false;

  EstadoHazte get estado => _estado;

  Future<void> suscribirme() async {
    if (_estado == EstadoHazte.cargando) return;
    _estado = EstadoHazte.cargando;
    notifyListeners();

    try {
      await _activarPremium();
      _estado = EstadoHazte.exito;
    } catch (_) {
      _estado = EstadoHazte.error;
    }
    if (!_cerrado) notifyListeners();
  }

  @override
  void dispose() {
    _cerrado = true;
    super.dispose();
  }
}