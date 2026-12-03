import '../entities/oferta.dart';
import '../repositories/ofertas_repository.dart';

class ObservarOfertas {
  const ObservarOfertas(this._repositorio);

  final OfertasRepository _repositorio;

  Stream<List<Oferta>> call() => _repositorio.observar();
}