import '../entities/entrenador.dart';
import '../repositories/entrenadores_repository.dart';

class ObservarEntrenadores {
  const ObservarEntrenadores(this._repositorio);

  final EntrenadoresRepository _repositorio;

  Stream<List<Entrenador>> call() => _repositorio.observar();
}
