
import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../domain/entities/oferta.dart';
import '../../../domain/entities/tipo_oferta.dart';
import '../../../domain/use_cases/observar_ofertas.dart';
import '../../core/estado_pantalla.dart';

class TiendaViewModel extends ChangeNotifier {
  TiendaViewModel({
    required ObservarOfertas observarOfertas,
    bool esPremium = false,
  })  : _observarOfertas = observarOfertas,
        _esPremium = esPremium {
    _suscribir();
  }

  final ObservarOfertas _observarOfertas;

  StreamSubscription<List<Oferta>>? _suscripcion;

  EstadoPantalla _estado = EstadoPantalla.cargando;
  List<Oferta> _activas = const [];
  TipoOferta? _filtro;
  bool _esPremium;

  EstadoPantalla get estado =>
      _estado == EstadoPantalla.datos && ofertas.isEmpty
          ? EstadoPantalla.vacio
          : _estado;

  bool get esPremium => _esPremium;

  TipoOferta? get filtro => _filtro;

  List<Oferta> get ofertas => _filtro == null
      ? _activas
      : _activas.where((o) => o.tipo == _filtro).toList();

  void seleccionarFiltro(TipoOferta? tipo) {
    if (_filtro == tipo) return;
    _filtro = tipo;
    notifyListeners();
  }

  void actualizarPremium(bool valor) {
    if (_esPremium == valor) return;
    _esPremium = valor;
    notifyListeners();
  }

  void reintentar() {
    _suscribir();
    notifyListeners();
  }

  void _suscribir() {
    _suscripcion?.cancel();
    _estado = EstadoPantalla.cargando;

    _suscripcion = _observarOfertas().listen(
      (lista) {
        _activas = lista.where((o) => o.activa).toList();
        _estado = EstadoPantalla.datos;
        notifyListeners();
      },
      onError: (Object _) {
        _estado = EstadoPantalla.error;
        notifyListeners();
      },
    );
  }

  static String precioNormalTexto(Oferta o) => _cop(o.precioNormal);

  static String precioPromocionTexto(Oferta o) =>
      _cop(o.precioNormal * (1 - o.descuentoGeneral / 100));

  static String precioPremiumTexto(Oferta o) => o.gratisPremium
      ? 'GRATIS'
      : _cop(o.precioNormal * (1 - o.descuentoPremium / 100));

  static String precioFinalTexto(Oferta o, {required bool esPremium}) =>
      esPremium ? precioPremiumTexto(o) : precioPromocionTexto(o);

  static String descuentoTexto(Oferta o, {required bool esPremium}) {
    if (esPremium) {
      if (o.gratisPremium) return 'GRATIS';
      return o.descuentoPremium > 0 ? '-${o.descuentoPremium.round()}%' : '';
    }
    return o.descuentoGeneral > 0 ? '-${o.descuentoGeneral.round()}%' : '';
  }

  @override
  void dispose() {
    _suscripcion?.cancel();
    super.dispose();
  }
}

String _cop(num valor) {
  final entero = valor.round().toString();
  final conPuntos = entero.replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (_) => '.',
  );
  return '\$$conPuntos';
}