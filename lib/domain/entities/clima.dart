/// El clima actual del lugar donde entrena la persona.
class Clima {
  const Clima({required this.temperatura, required this.lluvia});

  /// Temperatura en grados centígrados.
  final double temperatura;

  /// Lluvia en milímetros.
  final double lluvia;

  /// Regla de la guía: si llovió algo, el clima es lluvioso.
  bool get llueve => lluvia > 0;
}