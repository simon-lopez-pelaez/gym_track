import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../domain/entities/dia_plan.dart';
import '../../../domain/entities/ejercicio.dart';
import '../../../domain/entities/grupo_muscular.dart';
import '../../../domain/entities/lugar.dart';
import '../../../domain/use_cases/observar_ejercicios.dart';
import '../../../domain/use_cases/observar_plan.dart';

enum EstadoRutina {
  cargando,
  error,

  /// No hay plan guardado, o ningún día está activo.
  sinPlan,

  /// Hoy no es un día de entrenamiento.
  descanso,

  /// Hoy se entrena, pero no hay ejercicios para ese grupo y lugar.
  sinEjercicios,

  conEjercicios,
}

class RutinaViewModel extends ChangeNotifier {
  RutinaViewModel({
    required ObservarEjercicios observarEjercicios,
    required ObservarPlan observarPlan,
    DateTime Function()? ahora,
  })  : _observarEjercicios = observarEjercicios,
        _observarPlan = observarPlan,
        _ahora = ahora ?? DateTime.now {
    _suscribir();
  }

  final ObservarEjercicios _observarEjercicios;
  final ObservarPlan _observarPlan;
  final DateTime Function() _ahora;

  StreamSubscription<List<DiaPlan>>? _subPlan;
  StreamSubscription<List<Ejercicio>>? _subEjercicios;

  List<DiaPlan>? _plan;
  List<Ejercicio>? _todos;

  EstadoRutina _estado = EstadoRutina.cargando;
  int _diaActual = 1;
  GrupoMuscular? _grupo;
  Lugar? _lugar;
  List<Ejercicio> _delDia = const [];

  EstadoRutina get estado => _estado;

  /// Nombre del día de hoy ("Martes").
  String get nombreDia => DiaPlan.nombresDias[_diaActual - 1];

  GrupoMuscular? get grupo => _grupo;
  Lugar? get lugar => _lugar;

  /// Ejercicios de hoy: ya filtrados por grupo y lugar del [DiaPlan] de hoy.
  List<Ejercicio> get ejercicios => _delDia;

  void reintentar() {
    _suscribir();
    notifyListeners();
  }

  void _suscribir() {
    _subPlan?.cancel();
    _subEjercicios?.cancel();
    _plan = null;
    _todos = null;
    _estado = EstadoRutina.cargando;

    _subPlan = _observarPlan().listen((plan) {
      _plan = plan;
      _recalcular();
    }, onError: (Object e) => _alFallar(e));

    _subEjercicios = _observarEjercicios().listen((lista) {
      _todos = lista;
      _recalcular();
    }, onError: (Object e) => _alFallar(e));
  }

  void _alFallar(Object e) {
    debugPrint('ERROR rutina: $e');
    _estado = EstadoRutina.error;
    notifyListeners();
  }

  void _recalcular() {
    final plan = _plan;
    final todos = _todos;
    if (plan == null || todos == null) return; // todavía falta una de las dos fuentes

    // DateTime.weekday: 1 = lunes … 7 = domingo.
    _diaActual = _ahora().weekday;
    _grupo = null;
    _lugar = null;
    _delDia = const [];

    if (!plan.any((d) => d.activo)) {
      _estado = EstadoRutina.sinPlan;
    } else {
      final hoy = plan.where((d) => d.dia == _diaActual).firstOrNull;
      if (hoy == null || !hoy.activo || hoy.grupo == null || hoy.lugar == null) {
        _estado = EstadoRutina.descanso;
      } else {
        _grupo = hoy.grupo;
        _lugar = hoy.lugar;
        _delDia = todos
            .where((e) => e.grupo == hoy.grupo && e.lugar == hoy.lugar)
            .toList();
        _estado = _delDia.isEmpty
            ? EstadoRutina.sinEjercicios
            : EstadoRutina.conEjercicios;
      }
    }
    notifyListeners();
  }

  @override
  void dispose() {
    _subPlan?.cancel();
    _subEjercicios?.cancel();
    super.dispose();
  }
}
