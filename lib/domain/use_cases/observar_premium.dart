import '../repositories/membresia_repository.dart';

class ObservarPremium {
  const ObservarPremium(this._repositorio);

  final MembresiaRepository _repositorio;

  Stream<bool> call() => _repositorio.observarPremium();
}