import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../domain/entities/entrenador.dart';
import '../../../domain/use_cases/borrar_entrenador.dart';
import '../../../domain/use_cases/guardar_entrenador.dart';
import '../../../domain/use_cases/observar_entrenadores.dart';
import '../../core/estado_pantalla.dart';

class AdminEntrenadoresViewModel extends ChangeNotifier {
  AdminEntrenadoresViewModel({
    required ObservarEntrenadores observarEntrenadores,
    required GuardarEntrenador guardarEntrenador,
    required BorrarEntrenador borrarEntrenador,
  })  : _observarEntrenadores = observarEntrenadores,
        _guardarEntrenador = guardarEntrenador,
        _borrarEntrenador = borrarEntrenador {
    _suscribir();
  }

  final ObservarEntrenadores _observarEntrenadores;
  final GuardarEntrenador _guardarEntrenador;
  final BorrarEntrenador _borrarEntrenador;

  static final RegExp _soloDiezDigitos = RegExp(r'^\d{10}$');

  StreamSubscription<List<Entrenador>>? _sub;

  EstadoPantalla _estado = EstadoPantalla.cargando;
  List<Entrenador> _entrenadores = const [];

  EstadoPantalla get estado => _estado;
  List<Entrenador> get entrenadores => _entrenadores;

  void reintentar() {
    _suscribir();
    notifyListeners();
  }

  void _suscribir() {
    _sub?.cancel();
    _estado = EstadoPantalla.cargando;
    _sub = _observarEntrenadores().listen((lista) {
      _entrenadores = lista;
      _estado = lista.isEmpty ? EstadoPantalla.vacio : EstadoPantalla.datos;
      notifyListeners();
    }, onError: (Object _) {
      _estado = EstadoPantalla.error;
      notifyListeners();
    });
  }

  // ---------- Validaciones (devuelven el mensaje de error o null) ----------

  String? validarNombre(String? valor) =>
      (valor ?? '').trim().isEmpty ? 'El nombre es obligatorio' : null;

  String? validarEspecialidad(String? valor) =>
      (valor ?? '').trim().isEmpty ? 'La especialidad es obligatoria' : null;

  String? validarAnios(String? valor) {
    final n = int.tryParse((valor ?? '').trim());
    if (n == null) return 'Ingresa un número entero';
    if (n < 0 || n > 60) return 'Los años deben estar entre 0 y 60';
    return null;
  }

  String? validarTelefono(String? valor) {
    final t = (valor ?? '').trim();
    if (t.isEmpty) return 'El teléfono es obligatorio';
    if (!_soloDiezDigitos.hasMatch(t)) return 'El teléfono debe tener 10 dígitos';
    return null;
  }

  /// Valida y guarda. Devuelve null si todo salió bien, o el mensaje de error.
  /// Si [id] es null o vacío se crea un entrenador nuevo.
  Future<String?> guardar({
    String? id,
    required String nombre,
    required String especialidad,
    required String anios,
    required String telefono,
    String descripcion = '',
    bool incluyeRutina = false,
    bool incluyeDieta = false,
    String horario = '',
  }) async {
    final error = validarNombre(nombre) ??
        validarEspecialidad(especialidad) ??
        validarAnios(anios) ??
        validarTelefono(telefono);
    if (error != null) return error;

    try {
      await _guardarEntrenador(Entrenador(
        id: id ?? '',
        nombre: nombre.trim(),
        especialidad: especialidad.trim(),
        anios: int.parse(anios.trim()),
        telefono: telefono.trim(),
        descripcion: descripcion.trim(),
        incluyeRutina: incluyeRutina,
        incluyeDieta: incluyeDieta,
        horario: horario.trim(),
      ));
      return null;
    } catch (_) {
      return 'No se pudo guardar el entrenador';
    }
  }

  /// Devuelve null si se borró, o el mensaje de error.
  Future<String?> borrar(String id) async {
    try {
      await _borrarEntrenador(id);
      return null;
    } catch (_) {
      return 'No se pudo eliminar el entrenador';
    }
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
