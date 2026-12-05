abstract class PerfilRepository {
  /// Guarda los datos corporales del usuario con la sesión iniciada.
  Future<void> guardarDatosCorporales({
    required int edad,
    required int alturaCm,
    required double pesoKg,
  });
}