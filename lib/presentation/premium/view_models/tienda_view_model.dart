
import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../domain/entities/oferta.dart';
import '../../../domain/use_cases/observar_ofertas.dart';
import '../../core/estado_pantalla.dart';

class TiendaViewModel extends ChangeNotifier {
  TiendaViewModel({
    required ObservarOfertas observarOfertas,
  }) : _observarOfertas = observarOfertas {
    _suscribir();
  }

  final ObservarOfertas _observarOfertas;

  StreamSubscription<List<Oferta>>? _suscripcion;

  EstadoPantalla _estado = EstadoPantalla.cargando;
  List<Oferta> _activas = const [];

  EstadoPantalla get estado => _estado;

  List<Oferta> get ofertas => _activas;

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
