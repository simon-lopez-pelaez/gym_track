import 'package:flutter/foundation.dart';

import '../../../domain/failures/falla.dart';
import '../../../domain/use_cases/registrar_usuario.dart';

class RegistroViewModel extends ChangeNotifier {
  RegistroViewModel(this._registrarUsuario);

  final RegistrarUsuario _registrarUsuario;
  bool _cerrado = false;

  bool cargando = false;
  bool verClave = false;
  String? error;

  String? validarNombre(String? valor) {
    if ((valor ?? '').trim().isEmpty) return 'Escribe tu nombre';
    return null;
  }

  String? validarCorreo(String? valor) {
    final texto = (valor ?? '').trim();
    if (texto.isEmpty) return 'Escribe tu correo';
    if (!texto.contains('@') || !texto.contains('.')) {
      return 'El correo no es válido';
    }
    return null;
  }

  String? validarClave(String? valor) {
    final texto = valor ?? '';
    if (texto.isEmpty) return 'Escribe una contraseña';
    if (texto.length < 8) return 'Mínimo 8 caracteres';
    return null;
  }

  String? validarConfirmacion(String? valor, String clave) {
    if ((valor ?? '').isEmpty) return 'Confirma tu contraseña';
    if (valor != clave) return 'Las contraseñas no coinciden';
    return null;
  }

  void alternarClave() {
    verClave = !verClave;
    _notificar();
  }

  /// Devuelve true si la cuenta se creó, para que la pantalla vuelva al login.
  Future<bool> registrar(String nombre, String correo, String clave) async {
    cargando = true;
    error = null;
    _notificar();
    var creada = false;
    try {
      await _registrarUsuario(nombre.trim(), correo.trim(), clave);
      creada = true;
    } on Falla catch (e) {
      error = _mensaje(e.codigo);
    }
    cargando = false;
    _notificar();
    return creada;
  }

  String _mensaje(String codigo) {
    switch (codigo) {
      case 'email-already-in-use':
        return 'Ese correo ya tiene una cuenta';
      case 'weak-password':
        return 'La contraseña es muy débil';
      case 'invalid-email':
        return 'El correo no es válido';
      case 'network-request-failed':
        return 'Sin conexión. Revisa tu internet';
      case 'permission-denied':
        return 'No se pudo guardar tu perfil. Intenta de nuevo';
      default:
        return 'No se pudo crear la cuenta';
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