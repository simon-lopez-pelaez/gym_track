import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../domain/entities/entrenamiento.dart';
import '../../domain/entities/grupo_muscular.dart';
import '../../domain/entities/lugar.dart';
import '../../domain/failures/falla.dart';
import '../../domain/repositories/entrenamientos_repository.dart';

/// Colección usuarios/{uid}/entrenamientos. Un documento por día entrenado,
/// con la fecha aaaa-mm-dd como id y los campos
/// { fecha, grupo, lugar, totalEjercicios, registrado }.
class EntrenamientosRepositoryImpl implements EntrenamientosRepository {
  EntrenamientosRepositoryImpl(this._db, this._auth);

  final FirebaseFirestore _db;
  final FirebaseAuth _auth;

  CollectionReference<Map<String, dynamic>> _coleccion(String uid) =>
      _db.collection('usuarios').doc(uid).collection('entrenamientos');

  @override
  Stream<List<Entrenamiento>> observar() {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return Stream.error(const Falla('sin-sesion'));
    return _coleccion(uid).snapshots().map(
          (datos) => [for (final doc in datos.docs) _desdeDoc(doc)],
        );
  }

  @override
  Future<void> registrar(Entrenamiento entrenamiento) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) throw const Falla('sin-sesion');
    try {
      await _coleccion(uid).doc(entrenamiento.id).set({
        'fecha': entrenamiento.id,
        'grupo': entrenamiento.grupo.name,
        'lugar': entrenamiento.lugar.name,
        'totalEjercicios': entrenamiento.totalEjercicios,
        'registrado': FieldValue.serverTimestamp(),
      });
    } on FirebaseException catch (e) {
      throw Falla(e.code);
    }
  }

  Entrenamiento _desdeDoc(QueryDocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data();
    return Entrenamiento(
      id: doc.id,
      grupo: _grupoDe(d['grupo'] as String?),
      lugar: _lugarDe(d['lugar'] as String?),
      totalEjercicios: (d['totalEjercicios'] as num?)?.toInt() ?? 0,
    );
  }

  GrupoMuscular _grupoDe(String? nombre) {
    for (final g in GrupoMuscular.values) {
      if (g.name == nombre) return g;
    }
    return GrupoMuscular.pecho;
  }

  Lugar _lugarDe(String? nombre) {
    for (final l in Lugar.values) {
      if (l.name == nombre) return l;
    }
    return Lugar.gimnasio;
  }
}