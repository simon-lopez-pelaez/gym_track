import '../repositories/perfil_repository.dart';

class GuardarDatosCorporales {
  const GuardarDatosCorporales(this._repositorio);

  final PerfilRepository _repositorio;

  Future<void> call({
    required int edad,
    required int alturaCm,
    required double pesoKg,
  }) =>
      _repositorio.guardarDatosCorporales(
        edad: edad,
        alturaCm: alturaCm,
        pesoKg: pesoKg,
      );
}