import '../repositories/auth_repository.dart';

class IniciarSesion {
  const IniciarSesion(this._repositorio);

  final AuthRepository _repositorio;

  Future<void> call(String correo, String clave) =>
      _repositorio.iniciarSesion(correo, clave);
}