import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../domain/failures/falla.dart';
import '../../domain/repositories/perfil_repository.dart';

/// Guarda los datos corporales en el documento usuarios/{uid}.
class PerfilRepositoryImpl implements PerfilRepository {
  PerfilRepositoryImpl(this._db, this._auth);

  final FirebaseFirestore _db;
  final FirebaseAuth _auth;

  @override
  Future<void> guardarDatosCorporales({
    required int edad,
    required int alturaCm,
    required double pesoKg,
  }) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) throw const Falla('sin-sesion');
    try {
      await _db.collection('usuarios').doc(uid).update({
        'edad': edad,
        'alturaCm': alturaCm,
        'pesoKg': pesoKg,
      });
    } on FirebaseException catch (e) {
      throw Falla(e.code);
    }
  }
}