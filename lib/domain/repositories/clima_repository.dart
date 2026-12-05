import '../entities/clima.dart';

abstract class ClimaRepository {
  /// Pide el clima actual. Lanza una [Falla] si no se pudo obtener.
  Future<Clima> obtener();
}