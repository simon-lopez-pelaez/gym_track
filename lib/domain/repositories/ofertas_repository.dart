import '../entities/oferta.dart';

abstract class OfertasRepository {
  Stream<List<Oferta>> observar();

  /// Si [oferta.id] está vacío crea una nueva; si no, reemplaza la existente.
  Future<void> guardar(Oferta oferta);

  Future<void> borrar(String id);
}