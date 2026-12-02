import '../entities/ejercicio.dart';
import '../repositories/ejercicios_repository.dart';

class GuardarEjercicio {
  const GuardarEjercicio(this._repositorio);

  final EjerciciosRepository _repositorio;

  Future<void> call(Ejercicio ejercicio) => _repositorio.guardar(ejercicio);
}
