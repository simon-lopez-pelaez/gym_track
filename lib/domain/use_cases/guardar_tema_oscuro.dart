import '../repositories/preferencias_repository.dart';

class GuardarTemaOscuro {
  const GuardarTemaOscuro(this._repositorio);

  final PreferenciasRepository _repositorio;

  Future<void> call(bool oscuro) => _repositorio.guardarTemaOscuro(oscuro);
}