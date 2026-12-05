import '../repositories/auth_repository.dart';

class RegistrarUsuario {
  const RegistrarUsuario(this._repositorio);

  final AuthRepository _repositorio;

  Future<void> call(String nombre, String correo, String clave) =>
      _repositorio.registrar(nombre, correo, clave);
}