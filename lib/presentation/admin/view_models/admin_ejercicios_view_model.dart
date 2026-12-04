import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../domain/entities/ejercicio.dart';
import '../../../domain/entities/grupo_muscular.dart';
import '../../../domain/entities/lugar.dart';
import '../../../domain/failures/falla.dart';
import '../../../domain/use_cases/borrar_ejercicio.dart';
import '../../../domain/use_cases/guardar_ejercicio.dart';
import '../../../domain/use_cases/observar_ejercicios.dart';
import '../../core/estado_pantalla.dart';

class AdminEjerciciosViewModel extends ChangeNotifier {
  AdminEjerciciosViewModel({
    required ObservarEjercicios observarEjercicios,
    required GuardarEjercicio guardarEjercicio,
    required BorrarEjercicio borrarEjercicio,
  })  : _observarEjercicios = observarEjercicios,
        _guardarEjercicio = guardarEjercicio,
        _borrarEjercicio = borrarEjercicio {
    _suscribir();
  }

  final ObservarEjercicios _observarEjercicios;
  final GuardarEjercicio _guardarEjercicio;
  final BorrarEjercicio _borrarEjercicio;

  StreamSubscription<List<Ejercicio>>? _sub;

  EstadoPantalla _estado = EstadoPantalla.cargando;
  List<Ejercicio> _ejercicios = const [];

  EstadoPantalla get estado => _estado;
  List<Ejercicio> get ejercicios => _ejercicios;

  void reintentar() {
    _suscribir();
    notifyListeners();
  }

  void _suscribir() {
    _sub?.cancel();
    _estado = EstadoPantalla.cargando;
    _sub = _observarEjercicios().listen((lista) {
      _ejercicios = lista;
      _estado = lista.isEmpty ? EstadoPantalla.vacio : EstadoPantalla.datos;
      notifyListeners();
    }, onError: (Object e) {
      debugPrint('ERROR ejercicios: $e');
      _estado = EstadoPantalla.error;
      notifyListeners();
    });
  }

  // ---------- Validaciones (devuelven el mensaje de error o null) ----------

  String? validarNombre(String? valor) =>
      (valor ?? '').trim().isEmpty ? 'El nombre es obligatorio' : null;

  String? validarGrupo(GrupoMuscular? valor) =>
      valor == null ? 'Elige un grupo muscular' : null;

  String? validarLugar(Lugar? valor) =>
      valor == null ? 'Elige un lugar' : null;

  String? validarSeries(String? valor) {
    final n = int.tryParse((valor ?? '').trim());
    if (n == null) return 'Ingresa un número entero';
    if (n < 1 || n > 10) return 'Las series deben estar entre 1 y 10';
    return null;
  }

  String? validarRepeticiones(String? valor) {
    final n = int.tryParse((valor ?? '').trim());
    if (n == null) return 'Ingresa un número entero';
    if (n < 1 || n > 100) return 'Las repeticiones deben estar entre 1 y 100';
    return null;
  }

  /// Valida y guarda. Devuelve null si todo salió bien, o el mensaje de error.
  /// Si [id] es null o vacío se crea un ejercicio nuevo.
  Future<String?> guardar({
    String? id,
    required String nombre,
    required GrupoMuscular? grupo,
    required Lugar? lugar,
    required String series,
    required String repeticiones,
    String descripcion = '',
    String consejos = '',
  }) async {
    final error = validarNombre(nombre) ??
        validarGrupo(grupo) ??
        validarLugar(lugar) ??
        validarSeries(series) ??
        validarRepeticiones(repeticiones);
    if (error != null) return error;

    try {
      await _guardarEjercicio(Ejercicio(
        id: id ?? '',
        nombre: nombre.trim(),
        grupo: grupo!,
        lugar: lugar!,
        series: int.parse(series.trim()),
        repeticiones: int.parse(repeticiones.trim()),
        descripcion: descripcion.trim(),
        consejos: consejos.trim(),
      ));
      return null;
    } catch (e) {
      debugPrint('ERROR guardar ejercicio: ${e is Falla ? e.codigo : e}');
      return 'No se pudo guardar el ejercicio';
    }
  }

  /// Devuelve null si se borró, o el mensaje de error.
  Future<String?> borrar(String id) async {
    try {
      await _borrarEjercicio(id);
      return null;
    } catch (e) {
      debugPrint('ERROR borrar ejercicio: ${e is Falla ? e.codigo : e}');
      return 'No se pudo eliminar el ejercicio';
    }
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
