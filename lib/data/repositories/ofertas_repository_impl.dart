import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/oferta.dart';
import '../../domain/failures/falla.dart';
import '../../domain/repositories/ofertas_repository.dart';
import '../dtos/oferta_dto.dart';

/// Colección `ofertas`: la lee todo usuario con sesión y solo la modifica
/// el administrador (lo controlan las reglas de Firestore).
class OfertasRepositoryImpl implements OfertasRepository {
  OfertasRepositoryImpl(this._db);

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _coleccion =>
      _db.collection('ofertas');

  @override
  Stream<List<Oferta>> observar() {
    return _coleccion.orderBy('titulo').snapshots().map(
          (datos) => [
            for (final doc in datos.docs) OfertaDto.fromDoc(doc).aEntidad(),
          ],
        );
  }

  /// Si el id está vacío crea una oferta nueva; si no, reemplaza la existente.
  @override
  Future<void> guardar(Oferta oferta) async {
    final datos = {
      'titulo': oferta.titulo,
      'descripcion': oferta.descripcion,
      'tipo': oferta.tipo.name,
      'precioNormal': oferta.precioNormal,
      'descuentoGeneral': oferta.descuentoGeneral,
      'descuentoPremium': oferta.descuentoPremium,
      'gratisPremium': oferta.gratisPremium,
      'etiquetaPromo': oferta.etiquetaPromo,
      'vigencia': oferta.vigencia,
      'beneficios': oferta.beneficios,
      'activa': oferta.activa,
    };
    try {
      if (oferta.id.isEmpty) {
        await _coleccion.add(datos);
      } else {
        await _coleccion.doc(oferta.id).set(datos);
      }
    } on FirebaseException catch (e) {
      throw Falla(e.code);
    }
  }

  @override
  Future<void> borrar(String id) async {
    try {
      await _coleccion.doc(id).delete();
    } on FirebaseException catch (e) {
      throw Falla(e.code);
    }
  }
}