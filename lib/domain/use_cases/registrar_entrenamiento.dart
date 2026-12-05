import '../entities/entrenamiento.dart';
import '../repositories/entrenamientos_repository.dart';

class RegistrarEntrenamiento {
  const RegistrarEntrenamiento(this._repositorio);

  final EntrenamientosRepository _repositorio;

  Future<void> call(Entrenamiento entrenamiento) =>
      _repositorio.registrar(entrenamiento);
}