import 'package:flutter/material.dart';

/// Tokens de la especificación UI/UX (oscuro y claro).
class TemaGymTrack {
  TemaGymTrack._();

  static const Color _exitoOscuro = Color(0xFF22C55E);
  static const Color _exitoClaro = Color(0xFF15803D);

  /// Verde de éxito según el brillo del tema actual.
  static Color exito(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
          ? _exitoOscuro
          : _exitoClaro;

  static ThemeData get oscuro => _construir(
        brillo: Brightness.dark,
        fondo: const Color(0xFF121417),
        superficie: const Color(0xFF1E2228),
        elevada: const Color(0xFF272D35),
        primario: const Color(0xFFFF6B1A),
        secundario: const Color(0xFF2F80ED),
        error: const Color(0xFFEF4444),
        texto: const Color(0xFFF5F7FA),
        textoSecundario: const Color(0xFF9AA4B2),
        borde: const Color(0xFF343B45),
      );

  static ThemeData get claro => _construir(
        brillo: Brightness.light,
        fondo: const Color(0xFFF4F6F8),
        superficie: const Color(0xFFFFFFFF),
        elevada: const Color(0xFFE9EEF3),
        primario: const Color(0xFFE85B0C),
        secundario: const Color(0xFF216BC5),
        error: const Color(0xFFDC2626),
        texto: const Color(0xFF18212B),
        textoSecundario: const Color(0xFF687585),
        borde: const Color(0xFFD8DEE6),
      );

  static ThemeData _construir({
    required Brightness brillo,
    required Color fondo,
    required Color superficie,
    required Color elevada,
    required Color primario,
    required Color secundario,
    required Color error,
    required Color texto,
    required Color textoSecundario,
    required Color borde,
  }) {
    final esquema = ColorScheme(
      brightness: brillo,
      primary: primario,
      onPrimary: Colors.white,
      secondary: secundario,
      onSecondary: Colors.white,
      error: error,
      onError: Colors.white,
      surface: superficie,
      onSurface: texto,
      onSurfaceVariant: textoSecundario,
      surfaceContainerHighest: elevada,
      outline: borde,
      outlineVariant: borde,
    );

    OutlineInputBorder borde12(Color color) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: color),
        );

    return ThemeData(
      useMaterial3: true,
      fontFamily: 'Roboto',
      colorScheme: esquema,
      scaffoldBackgroundColor: fondo,
      textTheme: const TextTheme(
        titleLarge: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        titleMedium: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        bodyMedium: TextStyle(fontSize: 14),
        bodySmall: TextStyle(fontSize: 12),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: fondo,
        foregroundColor: texto,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontFamily: 'Roboto',
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: texto,
        ),
      ),
      cardTheme: CardThemeData(
        color: superficie,
        surfaceTintColor: Colors.transparent,
        elevation: 2,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(64, 48),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(64, 48),
          foregroundColor: texto,
          side: BorderSide(color: borde),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: superficie,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: borde12(borde),
        enabledBorder: borde12(borde),
        focusedBorder: borde12(primario),
        errorBorder: borde12(error),
        focusedErrorBorder: borde12(error),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: elevada,
        side: BorderSide.none,
        shape: const StadiumBorder(),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        shape: CircleBorder(),
      ),
      dividerColor: borde,
    );
  }
}
