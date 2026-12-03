import 'package:flutter/foundation.dart';

import '../../../domain/failures/falla.dart';
import '../../../domain/use_cases/iniciar_sesion.dart';

class LoginViewModel extends ChangeNotifier {
  LoginViewModel(this._iniciarSesion);

  final IniciarSesion _iniciarSesion;
  bool _cerrado = false;

  bool cargando = false;
  bool verClave = false;
  String? error;

  String? validarCorreo(String? valor) {
    final texto = (valor ?? '').trim();
    if (texto.isEmpty) return 'Escribe tu correo';
    if (!texto.contains('@') || !texto.contains('.')) {
      return 'El correo no es válido';
    }
    return null;
  }

  String? validarClave(String? valor) {
    if ((valor ?? '').isEmpty) return 'Escribe tu contraseña';
    return null;
  }

  void alternarClave() {
    verClave = !verClave;
    _notificar();
  }

  Future<void> iniciar(String correo, String clave) async {
    cargando = true;
    error = null;
    _notificar();
    try {
      await _iniciarSesion(correo.trim(), clave);
    } on Falla catch (e) {
      error = _mensaje(e.codigo);
    }
    cargando = false;
    _notificar();
  }

  String _mensaje(String codigo) {
    switch (codigo) {
      case 'invalid-credential':
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-login-credentials':
        return 'Correo o contraseña incorrectos';
      case 'invalid-email':
        return 'El correo no es válido';
      case 'network-request-failed':
        return 'Sin conexión. Revisa tu internet';
      case 'too-many-requests':
        return 'Demasiados intentos. Espera un momento';
      default:
        return 'No se pudo iniciar sesión';
    }
  }

  void _notificar() {
    if (!_cerrado) notifyListeners();
  }

  @override
  void dispose() {
    _cerrado = true;
    super.dispose();
  }
}