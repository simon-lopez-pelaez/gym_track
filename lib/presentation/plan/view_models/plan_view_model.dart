import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../domain/entities/dia_plan.dart';
import '../../../domain/entities/grupo_muscular.dart';
import '../../../domain/entities/lugar.dart';
import '../../../domain/failures/falla.dart';
import '../../../domain/use_cases/guardar_plan.dart';
import '../../../domain/use_cases/observar_plan.dart';

enum EstadoPlan { cargando, error, listo }

class PlanViewModel extends ChangeNotifier {
  PlanViewModel({
    required ObservarPlan observarPlan,
    required GuardarPlan guardarPlan,
  })  : _observarPlan = observarPlan,
        _guardarPlan = guardarPlan {
    _suscribir();
  }

  final ObservarPlan _observarPlan;
  final GuardarPlan _guardarPlan;

  StreamSubscription<List<DiaPlan>>? _sub;

  EstadoPlan _estado = EstadoPlan.cargando;
  List<DiaPlan> _dias = DiaPlan.semanaVacia();
  bool _hayCambios = false;
  bool _guardando = false;

  EstadoPlan get estado => _estado;

  /// Copia editable de los 7 días (lunes a domingo).
  List<DiaPlan> get dias => List.unmodifiable(_dias);

  bool get guardando => _guardando;

  void reintentar() {
    _suscribir();
    notifyListeners();
  }

  void _suscribir() {
    _sub?.cancel();
    _estado = EstadoPlan.cargando;
    _sub = _observarPlan().listen((guardado) {
      // No pisar lo que la persona está editando con una emisión nueva.
      if (!_hayCambios) _dias = _normalizar(guardado);
      _estado = EstadoPlan.listo;
      notifyListeners();
    }, onError: (Object e) {
      debugPrint('ERROR plan: $e');
      _estado = EstadoPlan.error;
      notifyListeners();
    });
  }

  /// Siempre devuelve exactamente 7 días ordenados de lunes a domingo.
  List<DiaPlan> _normalizar(List<DiaPlan> origen) => List.generate(
        7,
        (i) => origen.where((d) => d.dia == i + 1).firstOrNull ??
            DiaPlan(dia: i + 1),
      );

  void _actualizar(int dia, DiaPlan Function(DiaPlan actual) cambio) {
    _dias = [for (final d in _dias) d.dia == dia ? cambio(d) : d];
    _hayCambios = true;
    notifyListeners();
  }

  void cambiarActivo(int dia, bool activo) =>
      _actualizar(dia, (d) => d.copyWith(activo: activo));

  void elegirGrupo(int dia, GrupoMuscular grupo) =>
      _actualizar(dia, (d) => d.copyWith(grupo: grupo));

  void elegirLugar(int dia, Lugar lugar) =>
      _actualizar(dia, (d) => d.copyWith(lugar: lugar));

  /// Devuelve el primer error de validación, o null si el plan es válido.
  /// Cada día activo debe tener grupo muscular y lugar.
  String? validar() {
    for (final d in _dias) {
      if (!d.activo) continue;
      if (d.grupo == null && d.lugar == null) {
        return '${d.nombre}: elige un grupo muscular y un lugar';
      }
      if (d.grupo == null) return '${d.nombre}: elige un grupo muscular';
      if (d.lugar == null) return '${d.nombre}: elige un lugar';
    }
    return null;
  }

  /// Devuelve null si se guardó, o el mensaje de error para mostrar.
  Future<String?> guardar() async {
    final error = validar();
    if (error != null) return error;

    _guardando = true;
    notifyListeners();
    try {
      await _guardarPlan(_dias);
      _hayCambios = false;
      return null;
    } catch (e) {
      debugPrint('ERROR guardar plan: ${e is Falla ? e.codigo : e}');
      return 'No se pudo guardar el plan';
    } finally {
      _guardando = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
