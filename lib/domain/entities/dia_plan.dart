import 'grupo_muscular.dart';
import 'lugar.dart';

/// Un día del plan semanal. [dia] sigue DateTime.weekday: 1 = lunes … 7 = domingo.
class DiaPlan {
  const DiaPlan({
    required this.dia,
    this.activo = false,
    this.grupo,
    this.lugar,
  });

  static const List<String> nombresDias = [
    'Lunes',
    'Martes',
    'Miércoles',
    'Jueves',
    'Viernes',
    'Sábado',
    'Domingo',
  ];

  final int dia;
  final bool activo;
  final GrupoMuscular? grupo;
  final Lugar? lugar;

  String get nombre => nombresDias[dia - 1];

  DiaPlan copyWith({bool? activo, GrupoMuscular? grupo, Lugar? lugar}) =>
      DiaPlan(
        dia: dia,
        activo: activo ?? this.activo,
        grupo: grupo ?? this.grupo,
        lugar: lugar ?? this.lugar,
      );

  /// Los 7 días sin entrenamiento configurado.
  static List<DiaPlan> semanaVacia() =>
      List.generate(7, (i) => DiaPlan(dia: i + 1));
}
