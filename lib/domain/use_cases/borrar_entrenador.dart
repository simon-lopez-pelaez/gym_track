import '../repositories/entrenadores_repository.dart';

class BorrarEntrenador {
  const BorrarEntrenador(this._repositorio);

  final EntrenadoresRepository _repositorio;

  Future<void> call(String id) => _repositorio.borrar(id);
}
