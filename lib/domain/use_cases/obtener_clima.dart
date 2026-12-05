import '../entities/clima.dart';
import '../repositories/clima_repository.dart';

class ObtenerClima {
  const ObtenerClima(this._repositorio);

  final ClimaRepository _repositorio;

  Future<Clima> call() => _repositorio.obtener();
}