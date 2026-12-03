import 'grupo_muscular.dart';
import 'lugar.dart';

class Ejercicio {
  const Ejercicio({
    required this.id,
    required this.nombre,
    required this.grupo,
    required this.lugar,
    required this.series,
    required this.repeticiones,
    this.descripcion = '',
    this.consejos = '',
  });

  /// Vacío mientras el ejercicio todavía no se ha guardado.
  final String id;
  final String nombre;
  final GrupoMuscular grupo;
  final Lugar lugar;
  final int series;
  final int repeticiones;
  final String descripcion;
  final String consejos;

  String get resumen => '$series series x $repeticiones repeticiones';

  Ejercicio copyWith({String? id}) => Ejercicio(
        id: id ?? this.id,
        nombre: nombre,
        grupo: grupo,
        lugar: lugar,
        series: series,
        repeticiones: repeticiones,
        descripcion: descripcion,
        consejos: consejos,
      );
}
