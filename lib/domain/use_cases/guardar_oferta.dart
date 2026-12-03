import '../entities/oferta.dart';
import '../repositories/ofertas_repository.dart';

class GuardarOferta {
  const GuardarOferta(this._repositorio);

  final OfertasRepository _repositorio;

  Future<void> call(Oferta oferta) => _repositorio.guardar(oferta);
}