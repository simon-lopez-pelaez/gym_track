import 'grupo_muscular.dart';
import 'lugar.dart';

/// Un entrenamiento completado. Hay uno por día.
class Entrenamiento {
  const Entrenamiento({
    required this.id,
    required this.grupo,
    required this.lugar,
    required this.totalEjercicios,
  });

  /// Fecha del entrenamiento en formato aaaa-mm-dd. Sirve de id.
  final String id;
  final GrupoMuscular grupo;
  final Lugar lugar;
  final int totalEjercicios;
}