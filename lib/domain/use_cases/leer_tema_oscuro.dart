import '../repositories/preferencias_repository.dart';

class LeerTemaOscuro {
  const LeerTemaOscuro(this._repositorio);

  final PreferenciasRepository _repositorio;

  Future<bool> call() => _repositorio.leerTemaOscuro();
}