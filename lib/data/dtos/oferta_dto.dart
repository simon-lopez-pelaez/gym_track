import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/oferta.dart';
import '../../domain/entities/tipo_oferta.dart';

/// Lee un documento de la colección ofertas y lo convierte en Oferta.
class OfertaDto {
  OfertaDto.fromDoc(QueryDocumentSnapshot<Map<String, dynamic>> doc)
      : id = doc.id,
        titulo = doc.data()['titulo'] as String? ?? '',
        descripcion = doc.data()['descripcion'] as String? ?? '',
        tipo = doc.data()['tipo'] as String? ?? '',
        precioNormal = (doc.data()['precioNormal'] as num?)?.toInt() ?? 0,
        descuentoGeneral =
            (doc.data()['descuentoGeneral'] as num?)?.toInt() ?? 0,
        descuentoPremium =
            (doc.data()['descuentoPremium'] as num?)?.toInt() ?? 0,
        gratisPremium = doc.data()['gratisPremium'] as bool? ?? false,
        etiquetaPromo = doc.data()['etiquetaPromo'] as String? ?? '',
        vigencia = doc.data()['vigencia'] as String? ?? '',
        beneficios = [
          for (final b in doc.data()['beneficios'] as List? ?? const []) '$b',
        ],
        activa = doc.data()['activa'] as bool? ?? true;

  final String id;
  final String titulo;
  final String descripcion;
  final String tipo;
  final int precioNormal;
  final int descuentoGeneral;
  final int descuentoPremium;
  final bool gratisPremium;
  final String etiquetaPromo;
  final String vigencia;
  final List<String> beneficios;
  final bool activa;

  Oferta aEntidad() {
    return Oferta(
      id: id,
      titulo: titulo,
      descripcion: descripcion,
      tipo: _tipoDe(tipo),
      precioNormal: precioNormal,
      descuentoGeneral: descuentoGeneral,
      descuentoPremium: descuentoPremium,
      gratisPremium: gratisPremium,
      etiquetaPromo: etiquetaPromo,
      vigencia: vigencia,
      beneficios: beneficios,
      activa: activa,
    );
  }

  static TipoOferta _tipoDe(String nombre) {
    for (final t in TipoOferta.values) {
      if (t.name == nombre) return t;
    }
    return TipoOferta.rutina;
  }
}