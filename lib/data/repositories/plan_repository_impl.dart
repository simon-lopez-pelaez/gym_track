import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../domain/entities/dia_plan.dart';
import '../../domain/entities/grupo_muscular.dart';
import '../../domain/entities/lugar.dart';
import '../../domain/failures/falla.dart';
import '../../domain/repositories/plan_repository.dart';

/// Plan semanal por usuario: colección `usuarios/{uid}/plan`, un documento por
/// día con id "1" (lunes) … "7" (domingo) y los campos
/// { dia, activo, grupo, lugar }. `grupo` y `lugar` usan el nombre del enum.
/// Coincide con la regla de Firestore `match /usuarios/{uid}/plan/{dia}`.
class PlanRepositoryImpl implements PlanRepository {
  PlanRepositoryImpl(this._db, this._auth);

  final FirebaseFirestore _db;
  final FirebaseAuth _auth;

  CollectionReference<Map<String, dynamic>> _coleccion() {
    final uid = _auth.currentUser?.uid;
    if (uid == null) throw const Falla('sin-sesion');
    return _db.collection('usuarios').doc(uid).collection('plan');
  }

  @override
  Stream<List<DiaPlan>> observar() {
    try {
      return _coleccion().snapshots().map((snap) {
        final dias = snap.docs.map(_desdeDoc).whereType<DiaPlan>().toList();
        dias.sort((a, b) => a.dia.compareTo(b.dia));
        return dias; // lista vacía = todavía sin plan
      });
    } on Falla catch (e) {
      return Stream.error(e);
    }
  }

  @override
  Future<void> guardar(List<DiaPlan> plan) async {
    try {
      final coleccion = _coleccion();
      final lote = _db.batch();
      for (final d in plan) {
        lote.set(coleccion.doc('${d.dia}'), {
          'dia': d.dia,
          'activo': d.activo,
          'grupo': d.grupo?.name,
          'lugar': d.lugar?.name,
        });
      }
      await lote.commit();
    } on FirebaseException catch (e) {
      throw Falla(e.code);
    }
  }

  DiaPlan? _desdeDoc(QueryDocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data();
    final dia = (d['dia'] as num?)?.toInt() ?? int.tryParse(doc.id);
    if (dia == null || dia < 1 || dia > 7) return null;
    return DiaPlan(
      dia: dia,
      activo: d['activo'] == true,
      grupo: GrupoMuscular.values.where((g) => g.name == d['grupo']).firstOrNull,
      lugar: Lugar.values.where((l) => l.name == d['lugar']).firstOrNull,
    );
  }
}
