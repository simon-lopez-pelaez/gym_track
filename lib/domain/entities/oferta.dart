import 'tipo_oferta.dart';

/// Precios en pesos COP; descuentos en porcentaje (0 a 100).
class Oferta {
  const Oferta({
    required this.id,
    required this.titulo,
    required this.tipo,
    required this.precioNormal,
    this.descripcion = '',
    this.descuentoGeneral = 0,
    this.descuentoPremium = 0,
    this.gratisPremium = false,
    this.etiquetaPromo = '',
    this.vigencia = '',
    this.beneficios = const [],
    this.activa = true,
  });

  /// Vacío mientras la oferta todavía no se ha guardado.
  final String id;
  final String titulo;
  final TipoOferta tipo;
  final int precioNormal;
  final String descripcion;
  final int descuentoGeneral;
  final int descuentoPremium;
  final bool gratisPremium;
  final String etiquetaPromo;
  final String vigencia;
  final List<String> beneficios;
  final bool activa;

  Oferta copyWith({String? id}) => Oferta(
        id: id ?? this.id,
        titulo: titulo,
        tipo: tipo,
        precioNormal: precioNormal,
        descripcion: descripcion,
        descuentoGeneral: descuentoGeneral,
        descuentoPremium: descuentoPremium,
        gratisPremium: gratisPremium,
        etiquetaPromo: etiquetaPromo,
        vigencia: vigencia,
        beneficios: beneficios,
        activa: activa,
      );
}