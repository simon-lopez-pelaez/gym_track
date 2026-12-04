import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../domain/entities/dia_plan.dart';
import '../../domain/failures/falla.dart';
import '../../domain/repositories/plan_repository.dart';
import '../dtos/dia_plan_dto.dart';

class PlanRepositoryImpl implements PlanRepository {
  PlanRepositoryImpl(this._auth, this._db);

  final FirebaseAuth _auth;
  final FirebaseFirestore _db;

  /// El plan es de cada usuario: usuarios/{uid}/plan/{dia}.
  CollectionReference<Map<String, dynamic>> _coleccion(String uid) =>
      _db.collection('usuarios').doc(uid).collection('plan');

  @override
  Stream<List<DiaPlan>> observar() {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return Stream.error(const Falla('sin-sesion'));
    return _coleccion(uid).orderBy('dia').snapshots().map(
          (datos) => [
            for (final doc in datos.docs) DiaPlanDto.fromDoc(doc).aEntidad(),
          ],
        );
  }

  @override
  Future<void> guardar(List<DiaPlan> plan) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) throw const Falla('sin-sesion');
    try {
      for (final dia in plan) {
        await _coleccion(uid).doc('${dia.dia}').set({
          'dia': dia.dia,
          'activo': dia.activo,
          'grupo': dia.grupo?.name,
          'lugar': dia.lugar?.name,
        });
      }
    } on FirebaseException catch (e) {
      throw Falla(e.code);
    }
  }
}