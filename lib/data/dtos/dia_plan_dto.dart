import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/dia_plan.dart';
import '../../domain/entities/grupo_muscular.dart';
import '../../domain/entities/lugar.dart';

/// Lee un documento de usuarios/{uid}/plan y lo convierte en DiaPlan.
class DiaPlanDto {
  DiaPlanDto.fromDoc(QueryDocumentSnapshot<Map<String, dynamic>> doc)
      : dia = (doc.data()['dia'] as num?)?.toInt() ?? 1,
        activo = doc.data()['activo'] as bool? ?? false,
        grupo = doc.data()['grupo'] as String?,
        lugar = doc.data()['lugar'] as String?;

  final int dia;
  final bool activo;
  final String? grupo;
  final String? lugar;

  DiaPlan aEntidad() {
    return DiaPlan(
      dia: dia,
      activo: activo,
      grupo: _grupoDe(grupo),
      lugar: _lugarDe(lugar),
    );
  }

  static GrupoMuscular? _grupoDe(String? nombre) {
    for (final g in GrupoMuscular.values) {
      if (g.name == nombre) return g;
    }
    return null;
  }

  static Lugar? _lugarDe(String? nombre) {
    for (final l in Lugar.values) {
      if (l.name == nombre) return l;
    }
    return null;
  }
}