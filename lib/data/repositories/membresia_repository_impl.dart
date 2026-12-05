import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../domain/failures/falla.dart';
import '../../domain/repositories/membresia_repository.dart';

/// La membresía vive en el campo `premium` de usuarios/{uid}.
/// La suscripción es simulada: no hay ningún cobro real.
class MembresiaRepositoryImpl implements MembresiaRepository {
  MembresiaRepositoryImpl(this._db, this._auth);

  final FirebaseFirestore _db;
  final FirebaseAuth _auth;

  @override
  Stream<bool> observarPremium() {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return Stream.error(const Falla('sin-sesion'));
    return _db
        .collection('usuarios')
        .doc(uid)
        .snapshots()
        .map((doc) => doc.data()?['premium'] == true);
  }

  @override
  Future<void> activarPremium() async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) throw const Falla('sin-sesion');
    try {
      await _db.collection('usuarios').doc(uid).update({'premium': true});
    } on FirebaseException catch (e) {
      throw Falla(e.code);
    }
  }
}