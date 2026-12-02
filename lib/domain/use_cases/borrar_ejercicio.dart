import '../repositories/ejercicios_repository.dart';

class BorrarEjercicio {
  const BorrarEjercicio(this._repositorio);

  final EjerciciosRepository _repositorio;

  Future<void> call(String id) => _repositorio.borrar(id);
}
