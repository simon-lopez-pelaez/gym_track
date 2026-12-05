import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/repositories/preferencias_repository.dart';

/// Guarda los ajustes de la persona en las preferencias del dispositivo.
class PreferenciasRepositoryImpl implements PreferenciasRepository {
  PreferenciasRepositoryImpl(this._prefs);

  final SharedPreferencesAsync _prefs;

  static const String _claveTema = 'tema_oscuro';

  @override
  Future<bool> leerTemaOscuro() async {
    return await _prefs.getBool(_claveTema) ?? true;
  }

  @override
  Future<void> guardarTemaOscuro(bool oscuro) {
    return _prefs.setBool(_claveTema, oscuro);
  }
}