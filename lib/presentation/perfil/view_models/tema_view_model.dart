import 'package:flutter/foundation.dart';

import '../../../domain/use_cases/guardar_tema_oscuro.dart';
import '../../../domain/use_cases/leer_tema_oscuro.dart';

/// Recuerda si la app usa el tema oscuro o el claro.
class TemaViewModel extends ChangeNotifier {
  TemaViewModel(this._leer, this._guardar);

  final LeerTemaOscuro _leer;
  final GuardarTemaOscuro _guardar;

  bool oscuro = true;

  /// Lee la preferencia guardada. Se llama una vez antes de abrir la app.
  Future<void> cargar() async {
    oscuro = await _leer();
    notifyListeners();
  }

  Future<void> cambiar(bool valor) async {
    oscuro = valor;
    notifyListeners();
    await _guardar(valor);
  }
}