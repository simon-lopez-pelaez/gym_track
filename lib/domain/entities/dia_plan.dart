import 'package:gym_track/domain/entities/dia_semana.dart';
import 'package:gym_track/domain/entities/grupo_muscular.dart';
import 'package:gym_track/domain/entities/lugar.dart';

class DiaPlan {
  const DiaPlan({
    required this.dia,
    required this.entrena,
    this.grupo,
    this.lugar,
  });

  final DiaSemana dia;
  final bool entrena;
  final GrupoMuscular? grupo;
  final Lugar? lugar;
}