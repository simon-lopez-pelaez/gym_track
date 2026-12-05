import '../entities/usuario.dart';
import '../repositories/auth_repository.dart';

class ObservarSesion {
  const ObservarSesion(this._repositorio);

  final AuthRepository _repositorio;

  Stream<Usuario?> call() => _repositorio.observarSesion();
}