import '../repositories/membresia_repository.dart';

class ActivarPremium {
  const ActivarPremium(this._repositorio);

  final MembresiaRepository _repositorio;

  Future<void> call() => _repositorio.activarPremium();
}