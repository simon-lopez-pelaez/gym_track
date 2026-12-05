abstract class MembresiaRepository {
  /// Emite true si el usuario autenticado es premium, y vuelve a emitir
  /// cada vez que su membresía cambia.
  Stream<bool> observarPremium();

  /// Simula la suscripción: marca al usuario autenticado como premium.
  Future<void> activarPremium();
}