
import 'package:flutter/foundation.dart';

import '../../../domain/use_cases/activar_premium.dart';

enum EstadoHazte { inicial, cargando, exito, error }

class HaztePremiumViewModel extends ChangeNotifier {
  HaztePremiumViewModel({required ActivarPremium activarPremium})
      : _activarPremium = activarPremium;

  final ActivarPremium _activarPremium;

  EstadoHazte _estado = EstadoHazte.inicial;

  EstadoHazte get estado => _estado;
}
