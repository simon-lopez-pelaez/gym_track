import 'package:flutter/foundation.dart';

import '../../../domain/failures/falla.dart';
import '../../../domain/use_cases/activar_premium.dart';

class HaztePremiumViewModel extends ChangeNotifier {
  HaztePremiumViewModel(this._activarPremium);

  final ActivarPremium _activarPremium;
  bool _cerrado = false;

  static const String precioMensual = r'$29.900 COP / mes';

  static const List<String> beneficios = [
    'Entrenador personal',
    'Plan de dieta personalizado',
    'Descuento de hasta 70% en planes',
    'Ofertas exclusivas',
  ];

  bool activando = false;
  bool exito = false;
  String? error;

  /// Simula la suscripción: marca al usuario como premium.
  Future<void> suscribir() async {
    activando = true;
    error = null;
    _notificar();
    try {
      await _activarPremium();
      exito = true;
    } on Falla catch (e) {
      error = e.codigo == 'permission-denied'
          ? 'No tienes permiso para suscribirte'
          : 'No se pudo completar la suscripción';
    }
    activando = false;
    _notificar();
  }

  void _notificar() {
    if (!_cerrado) notifyListeners();
  }

  @override
  void dispose() {
    _cerrado = true;
    super.dispose();
  }
}