import 'package:flutter/material.dart';

/// Colores del diseño de Gym Track, para tema oscuro y tema claro.
class ColoresGym {
  // Tema oscuro
  static const Color fondoOscuro = Color(0xFF121417);
  static const Color superficieOscuro = Color(0xFF1E2228);
  static const Color elevadaOscuro = Color(0xFF272D35);
  static const Color primarioOscuro = Color(0xFFFF6B1A);
  static const Color secundarioOscuro = Color(0xFF2F80ED);
  static const Color exitoOscuro = Color(0xFF22C55E);
  static const Color errorOscuro = Color(0xFFEF4444);
  static const Color premiumOscuro = Color(0xFFF5B301);
  static const Color textoOscuro = Color(0xFFF5F7FA);
  static const Color textoSecundarioOscuro = Color(0xFF9AA4B2);
  static const Color bordeOscuro = Color(0xFF343B45);

  // Tema claro
  static const Color fondoClaro = Color(0xFFF4F6F8);
  static const Color superficieClaro = Color(0xFFFFFFFF);
  static const Color elevadaClaro = Color(0xFFE9EEF3);
  static const Color primarioClaro = Color(0xFFE85B0C);
  static const Color secundarioClaro = Color(0xFF216BC5);
  static const Color exitoClaro = Color(0xFF15803D);
  static const Color errorClaro = Color(0xFFDC2626);
  static const Color premiumClaro = Color(0xFFB98200);
  static const Color textoClaro = Color(0xFF18212B);
  static const Color textoSecundarioClaro = Color(0xFF687585);
  static const Color bordeClaro = Color(0xFFD8DEE6);

  /// Dorado premium según el tema activo. Úsalo en las pantallas.
  static Color premiumDe(BuildContext context) {
    final oscuro = Theme.of(context).brightness == Brightness.dark;
    return oscuro ? premiumOscuro : premiumClaro;
  }

  /// Verde de éxito según el tema activo.
  static Color exitoDe(BuildContext context) {
    final oscuro = Theme.of(context).brightness == Brightness.dark;
    return oscuro ? exitoOscuro : exitoClaro;
  }
}