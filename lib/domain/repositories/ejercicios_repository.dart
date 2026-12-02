import '../entities/ejercicio.dart';

abstract class EjerciciosRepository {
  Stream<List<Ejercicio>> observar();

  /// Si [ejercicio.id] está vacío crea uno nuevo; si no, reemplaza el existente.
  Future<void> guardar(Ejercicio ejercicio);

  Future<void> borrar(String id);
}
