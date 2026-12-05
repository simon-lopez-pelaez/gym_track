import '../entities/entrenamiento.dart';
import '../repositories/entrenamientos_repository.dart';

class ObservarEntrenamientos {
  const ObservarEntrenamientos(this._repositorio);

  final EntrenamientosRepository _repositorio;

  Stream<List<Entrenamiento>> call() => _repositorio.observar();
}