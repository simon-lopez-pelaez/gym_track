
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

  /// Si el filtro actual no deja ninguna oferta, la pantalla muestra "vacío".
  EstadoPantalla get estado =>
      _estado == EstadoPantalla.datos && ofertas.isEmpty
          ? EstadoPantalla.vacio
          : _estado;

  bool get esPremium => _esPremium;

  /// Tipo seleccionado en los chips; null significa "Todos".
  TipoOferta? get filtro => _filtro;

  /// Solo ofertas activas, filtradas por tipo.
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

  @override
  void dispose() {
    _suscripcion?.cancel();
    super.dispose();
  }
}
