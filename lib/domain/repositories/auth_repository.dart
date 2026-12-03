import '../entities/usuario.dart';

abstract class AuthRepository {
  /// Emite el usuario con sesión iniciada, o null si no hay sesión.
  /// Vuelve a emitir cuando cambia la sesión o los datos del usuario.
  Stream<Usuario?> observarSesion();

  Future<void> iniciarSesion(String correo, String clave);

  /// Crea la cuenta con el rol de usuario normal. No deja la sesión abierta:
  /// después de registrar, la persona inicia sesión.
  Future<void> registrar(String nombre, String correo, String clave);

  Future<void> cerrarSesion();
}