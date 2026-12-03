import 'package:gym_track/domain/entities/tipo_oferta.dart';

// id vacío ('') significa "oferta nueva".
// Precios en pesos COP; descuentos en porcentaje (0 a 100).
class Oferta {
  const Oferta({
    required this.id,
    required this.titulo,
    required this.descripcion,
    required this.tipo,
    required this.precioNormal,
    required this.descuentoGeneral,
    required this.descuentoPremium,
    required this.gratisPremium,
    required this.etiqueta,
    required this.vigencia,
    required this.beneficios,
    required this.activa,
  });

  final String id;
  final String titulo;
  final String descripcion;
  final TipoOferta tipo;
  final int precioNormal;
  final int descuentoGeneral;
  final int descuentoPremium;
  final bool gratisPremium;
  final String etiqueta;
  final String vigencia;
  final List<String> beneficios;
  final bool activa;
}