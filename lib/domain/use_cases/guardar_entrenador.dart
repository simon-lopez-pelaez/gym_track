import '../entities/entrenador.dart';
import '../repositories/entrenadores_repository.dart';

class GuardarEntrenador {
  const GuardarEntrenador(this._repositorio);

  final EntrenadoresRepository _repositorio;

  Future<void> call(Entrenador entrenador) => _repositorio.guardar(entrenador);
}
