import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../domain/entities/usuario.dart';
import '../../../domain/use_cases/cerrar_sesion.dart';
import '../../../domain/use_cases/observar_sesion.dart';

/// Sabe quién tiene la sesión iniciada. La app lo usa para decidir
/// si muestra el login o el menú principal.
class SesionViewModel extends ChangeNotifier {
  SesionViewModel(ObservarSesion observar, this._cerrarSesion) {
    _suscripcion = observar().listen(
      (nuevo) {
        final eraNulo = usuario == null;
        usuario = nuevo;
        // Si ya estaba en el login y sigue sin sesión, no se repinta nada.
        if (!cargando && eraNulo && nuevo == null) return;
        cargando = false;
        _notificar();
      },
      onError: (_) {
        usuario = null;
        cargando = false;
        _notificar();
      },
    );
  }

  final CerrarSesion _cerrarSesion;
  late final StreamSubscription<Usuario?> _suscripcion;
  bool _cerrado = false;

  bool cargando = true;
  Usuario? usuario;

  Future<void> cerrarSesion() => _cerrarSesion();

  void _notificar() {
    if (!_cerrado) notifyListeners();
  }

  @override
  void dispose() {
    _cerrado = true;
    _suscripcion.cancel();
    super.dispose();
  }
}