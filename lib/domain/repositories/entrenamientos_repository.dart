import '../entities/entrenamiento.dart';

abstract class EntrenamientosRepository {
  /// Emite los entrenamientos completados del usuario.
  Stream<List<Entrenamiento>> observar();

  /// Guarda el entrenamiento. Si ya existe uno con ese id, lo reemplaza.
  Future<void> registrar(Entrenamiento entrenamiento);
}