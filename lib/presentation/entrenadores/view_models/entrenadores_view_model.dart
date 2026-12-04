import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../domain/entities/entrenador.dart';
import '../../../domain/use_cases/observar_entrenadores.dart';
import '../../core/estado_pantalla.dart';

class EntrenadoresViewModel extends ChangeNotifier {
  EntrenadoresViewModel({
    required ObservarEntrenadores observarEntrenadores,
    bool esPremium = false,
  })  : _observarEntrenadores = observarEntrenadores,
        _esPremium = esPremium {
    _suscribir();
  }

  final ObservarEntrenadores _observarEntrenadores;

  StreamSubscription<List<Entrenador>>? _suscripcion;

  EstadoPantalla _estado = EstadoPantalla.cargando;
  List<Entrenador> _entrenadores = const [];
  bool _esPremium;

  EstadoPantalla get estado => _estado;

  List<Entrenador> get entrenadores => _entrenadores;

  /// Si es false, la pantalla oculta el teléfono y el horario con un candado.
  bool get esPremium => _esPremium;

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

    _suscripcion = _observarEntrenadores().listen(
      (lista) {
        _entrenadores = lista;
        _estado = lista.isEmpty ? EstadoPantalla.vacio : EstadoPantalla.datos;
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