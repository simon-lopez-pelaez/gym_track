import 'package:gym_track/domain/entities/grupo_muscular.dart';
import 'package:gym_track/domain/entities/lugar.dart';

// id vacío ('') significa "ejercicio nuevo".
class Ejercicio {
  const Ejercicio({
    required this.id,
    required this.nombre,
    required this.grupo,
    required this.lugar,
    required this.series,
    required this.repeticiones,
    required this.descripcion,
    required this.consejos,
  });

  final String id;
  final String nombre;
  final GrupoMuscular grupo;
  final Lugar lugar;
  final int series;
  final int repeticiones;
  final String descripcion;
  final String consejos;
}