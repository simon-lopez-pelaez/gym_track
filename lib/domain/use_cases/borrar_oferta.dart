import '../repositories/ofertas_repository.dart';

class BorrarOferta {
  const BorrarOferta(this._repositorio);

  final OfertasRepository _repositorio;

  Future<void> call(String id) => _repositorio.borrar(id);
}