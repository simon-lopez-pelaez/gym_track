
import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../domain/entities/oferta.dart';
import '../../../domain/use_cases/observar_ofertas.dart';
import '../../core/estado_pantalla.dart';

class AdminOfertasViewModel extends ChangeNotifier {
  AdminOfertasViewModel({
    required ObservarOfertas observarOfertas,
  }) : _observarOfertas = observarOfertas {
    _suscribir();
  }

  final ObservarOfertas _observarOfertas;

  StreamSubscription<List<Oferta>>? _suscripcion;
  EstadoPantalla _estado = EstadoPantalla.cargando;
  List<Oferta> _ofertas = const [];
  bool _cerrado = false;

  EstadoPantalla get estado => _estado;

  List<Oferta> get ofertas => _ofertas;

  void reintentar() {
    _suscribir();
    notifyListeners();
  }

  void _suscribir() {
    _suscripcion?.cancel();
    _estado = EstadoPantalla.cargando;

    _suscripcion = _observarOfertas().listen(
      (lista) {
        if (_cerrado) return;
        _ofertas = lista;
        _estado = lista.isEmpty ? EstadoPantalla.vacio : EstadoPantalla.datos;
        notifyListeners();
      },
      onError: (Object _) {
        if (_cerrado) return;
        _estado = EstadoPantalla.error;
        notifyListeners();
      },
    );
  }

  @override
  void dispose() {
    _cerrado = true;
    _suscripcion?.cancel();
    super.dispose();
  }
}
