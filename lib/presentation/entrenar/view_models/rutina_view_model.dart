import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../domain/entities/dia_plan.dart';
import '../../../domain/entities/ejercicio.dart';
import '../../../domain/entities/entrenamiento.dart';
import '../../../domain/entities/grupo_muscular.dart';
import '../../../domain/entities/lugar.dart';
import '../../../domain/failures/falla.dart';
import '../../../domain/use_cases/observar_ejercicios.dart';
import '../../../domain/use_cases/observar_entrenamientos.dart';
import '../../../domain/use_cases/observar_plan.dart';
import '../../../domain/use_cases/registrar_entrenamiento.dart';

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
    ObservarEntrenamientos? observarEntrenamientos,
    RegistrarEntrenamiento? registrarEntrenamiento,
    DateTime Function()? ahora,
  })  : _observarEjercicios = observarEjercicios,
        _observarPlan = observarPlan,
        _observarEntrenamientos = observarEntrenamientos,
        _registrarEntrenamiento = registrarEntrenamiento,
        _ahora = ahora ?? DateTime.now {
    _suscribir();
  }

  final ObservarEjercicios _observarEjercicios;
  final ObservarPlan _observarPlan;
  final ObservarEntrenamientos? _observarEntrenamientos;
  final RegistrarEntrenamiento? _registrarEntrenamiento;
  final DateTime Function() _ahora;

  StreamSubscription<List<DiaPlan>>? _subPlan;
  StreamSubscription<List<Ejercicio>>? _subEjercicios;
  StreamSubscription<List<Entrenamiento>>? _subEntrenamientos;

  List<DiaPlan>? _plan;
  List<Ejercicio>? _todos;
  List<Entrenamiento>? _entrenamientos;

  EstadoRutina _estado = EstadoRutina.cargando;
  int _diaActual = 1;
  GrupoMuscular? _grupo;
  Lugar? _lugar;
  List<Ejercicio> _delDia = const [];

  bool guardando = false;

  /// Mensaje de error de la última acción (por ejemplo, al guardar).
  String? errorAccion;

  EstadoRutina get estado => _estado;

  /// Nombre del día de hoy ("Martes").
  String get nombreDia => DiaPlan.nombresDias[_diaActual - 1];

  GrupoMuscular? get grupo => _grupo;
  Lugar? get lugar => _lugar;

  /// Ejercicios de hoy: ya filtrados por grupo y lugar del [DiaPlan] de hoy.
  List<Ejercicio> get ejercicios => _delDia;

  /// Es true si hoy ya hay un entrenamiento registrado.
  bool get completadaHoy {
    final lista = _entrenamientos;
    if (lista == null) return false;
    final id = _idDeHoy();
    for (final e in lista) {
      if (e.id == id) return true;
    }
    return false;
  }

  /// La vista usa esto para habilitar o no el botón "Marcar como completada".
  bool get puedeCompletar =>
      _estado == EstadoRutina.conEjercicios &&
      !completadaHoy &&
      !guardando &&
      _registrarEntrenamiento != null;

  void reintentar() {
    _suscribir();
    notifyListeners();
  }

  /// Registra el entrenamiento de hoy. Devuelve true si se guardó.
  Future<bool> marcarCompletada() async {
    final registrar = _registrarEntrenamiento;
    final grupo = _grupo;
    final lugar = _lugar;
    if (!puedeCompletar || registrar == null || grupo == null || lugar == null) {
      return false;
    }
    guardando = true;
    errorAccion = null;
    notifyListeners();
    var guardado = false;
    try {
      await registrar(
        Entrenamiento(
          id: _idDeHoy(),
          grupo: grupo,
          lugar: lugar,
          totalEjercicios: _delDia.length,
        ),
      );
      guardado = true;
    } on Falla catch (e) {
      errorAccion = e.codigo == 'permission-denied'
          ? 'No tienes permiso para guardar el entrenamiento'
          : 'No se pudo guardar el entrenamiento';
    }
    guardando = false;
    notifyListeners();
    return guardado;
  }

  /// Fecha de hoy en formato aaaa-mm-dd.
  String _idDeHoy() {
    final f = _ahora();
    final mes = f.month.toString().padLeft(2, '0');
    final dia = f.day.toString().padLeft(2, '0');
    return '${f.year}-$mes-$dia';
  }

  void _suscribir() {
    _subPlan?.cancel();
    _subEjercicios?.cancel();
    _subEntrenamientos?.cancel();
    _plan = null;
    _todos = null;
    _entrenamientos = null;
    _estado = EstadoRutina.cargando;

    _subPlan = _observarPlan().listen((plan) {
      _plan = plan;
      _recalcular();
    }, onError: (Object e) => _alFallar(e));

    _subEjercicios = _observarEjercicios().listen((lista) {
      _todos = lista;
      _recalcular();
    }, onError: (Object e) => _alFallar(e));

    _subEntrenamientos = _observarEntrenamientos?.call().listen((lista) {
      _entrenamientos = lista;
      notifyListeners();
    }, onError: (Object e) => debugPrint('ERROR entrenamientos: $e'));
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
    _subEntrenamientos?.cancel();
    super.dispose();
  }
}