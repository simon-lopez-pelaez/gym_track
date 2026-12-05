abstract class PreferenciasRepository {
  /// Es true si la persona eligió el tema oscuro. Por defecto es oscuro.
  Future<bool> leerTemaOscuro();

  Future<void> guardarTemaOscuro(bool oscuro);
}