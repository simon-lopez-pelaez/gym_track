import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/ejercicio.dart';
import '../../domain/entities/grupo_muscular.dart';
import '../../domain/entities/lugar.dart';

/// Lee un documento de la colección ejercicios y lo convierte en Ejercicio.
class EjercicioDto {
  EjercicioDto.fromDoc(QueryDocumentSnapshot<Map<String, dynamic>> doc)
      : id = doc.id,
        nombre = doc.data()['nombre'] as String? ?? '',
        grupo = doc.data()['grupo'] as String? ?? '',
        lugar = doc.data()['lugar'] as String? ?? '',
        series = (doc.data()['series'] as num?)?.toInt() ?? 1,
        repeticiones = (doc.data()['repeticiones'] as num?)?.toInt() ?? 1,
        descripcion = doc.data()['descripcion'] as String? ?? '',
        consejos = doc.data()['consejos'] as String? ?? '';

  final String id;
  final String nombre;
  final String grupo;
  final String lugar;
  final int series;
  final int repeticiones;
  final String descripcion;
  final String consejos;

  Ejercicio aEntidad() {
    return Ejercicio(
      id: id,
      nombre: nombre,
      grupo: _grupoDe(grupo),
      lugar: _lugarDe(lugar),
      series: series,
      repeticiones: repeticiones,
      descripcion: descripcion,
      consejos: consejos,
    );
  }

  static GrupoMuscular _grupoDe(String nombre) {
    for (final g in GrupoMuscular.values) {
      if (g.name == nombre) return g;
    }
    return GrupoMuscular.pecho;
  }

  static Lugar _lugarDe(String nombre) {
    for (final l in Lugar.values) {
      if (l.name == nombre) return l;
    }
    return Lugar.gimnasio;
  }
}