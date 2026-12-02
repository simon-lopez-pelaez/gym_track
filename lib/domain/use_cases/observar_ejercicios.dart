import '../entities/ejercicio.dart';
import '../repositories/ejercicios_repository.dart';

class ObservarEjercicios {
  const ObservarEjercicios(this._repositorio);

  final EjerciciosRepository _repositorio;

  Stream<List<Ejercicio>> call() => _repositorio.observar();
}
