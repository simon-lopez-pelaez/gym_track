import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/dia_plan.dart';
import '../../domain/entities/grupo_muscular.dart';
import '../../domain/entities/lugar.dart';
import '../../domain/failures/falla.dart';
import '../../domain/repositories/plan_repository.dart';

/// Documento `plan/semana` con el campo `dias`: lista de
/// { dia, activo, grupo, lugar }. `grupo` y `lugar` usan el nombre del enum.
///
/// OJO: por ahora hay un solo plan para toda la app. Cuando se quiera un plan
/// por usuario, cambiar el documento a `usuarios/{uid}/plan/semana`.
class PlanRepositoryImpl implements PlanRepository {
  PlanRepositoryImpl(this._db);

  final FirebaseFirestore _db;

  DocumentReference<Map<String, dynamic>> get _documento =>
      _db.collection('plan').doc('semana');

  @override
  Stream<List<DiaPlan>> observar() {
    return _documento.snapshots().map((snap) {
      final dias = snap.data()?['dias'];
      if (dias is! List) return <DiaPlan>[]; // todavía sin plan
      return dias
          .whereType<Map>()
          .map(_desdeMapa)
          .whereType<DiaPlan>()
          .toList();
    });
  }

  @override
  Future<void> guardar(List<DiaPlan> plan) async {
    try {
      await _documento.set({
        'dias': [
          for (final d in plan)
            {
              'dia': d.dia,
              'activo': d.activo,
              'grupo': d.grupo?.name,
              'lugar': d.lugar?.name,
            },
        ],
      });
    } on FirebaseException catch (e) {
      throw Falla(e.code);
    }
  }

  DiaPlan? _desdeMapa(Map<dynamic, dynamic> m) {
    final dia = (m['dia'] as num?)?.toInt();
    if (dia == null || dia < 1 || dia > 7) return null;
    return DiaPlan(
      dia: dia,
      activo: m['activo'] == true,
      grupo: GrupoMuscular.values.where((g) => g.name == m['grupo']).firstOrNull,
      lugar: Lugar.values.where((l) => l.name == m['lugar']).firstOrNull,
    );
  }
}
