import '../entities/entrenador.dart';

abstract class EntrenadoresRepository {
  Stream<List<Entrenador>> observar();

  /// Si [entrenador.id] está vacío crea uno nuevo; si no, reemplaza el existente.
  Future<void> guardar(Entrenador entrenador);

  Future<void> borrar(String id);
}
