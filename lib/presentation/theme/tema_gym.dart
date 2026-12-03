import 'package:flutter/material.dart';

import 'colores_gym.dart';

/// Los dos temas de la app. Se usan en MaterialApp (theme y darkTheme).
class TemaGym {
  static ThemeData get oscuro => _crear(
        brillo: Brightness.dark,
        fondo: ColoresGym.fondoOscuro,
        superficie: ColoresGym.superficieOscuro,
        elevada: ColoresGym.elevadaOscuro,
        primario: ColoresGym.primarioOscuro,
        secundario: ColoresGym.secundarioOscuro,
        error: ColoresGym.errorOscuro,
        texto: ColoresGym.textoOscuro,
        textoSecundario: ColoresGym.textoSecundarioOscuro,
        borde: ColoresGym.bordeOscuro,
      );

  static ThemeData get claro => _crear(
        brillo: Brightness.light,
        fondo: ColoresGym.fondoClaro,
        superficie: ColoresGym.superficieClaro,
        elevada: ColoresGym.elevadaClaro,
        primario: ColoresGym.primarioClaro,
        secundario: ColoresGym.secundarioClaro,
        error: ColoresGym.errorClaro,
        texto: ColoresGym.textoClaro,
        textoSecundario: ColoresGym.textoSecundarioClaro,
        borde: ColoresGym.bordeClaro,
      );

  static ThemeData _crear({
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
    );

    final marco = OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: borde),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: esquema,
      scaffoldBackgroundColor: fondo,
      appBarTheme: AppBarTheme(
        backgroundColor: fondo,
        foregroundColor: texto,
        elevation: 0,
      ),
      cardTheme: CardThemeData(
        color: superficie,
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: marco,
        enabledBorder: marco,
        focusedBorder: marco.copyWith(
          borderSide: BorderSide(color: primario, width: 2),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(88, 48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(88, 48),
          side: BorderSide(color: borde),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
      chipTheme: ChipThemeData(
        shape: const StadiumBorder(),
        side: BorderSide(color: borde),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: superficie,
        indicatorColor: primario.withValues(alpha: 0.2),
      ),
    );
  }
}