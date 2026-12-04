import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/entrenador.dart';
import '../../domain/failures/falla.dart';
import '../../domain/repositories/entrenadores_repository.dart';

/// Colección `entrenadores`. Cada documento:
/// nombre, especialidad, anios, telefono, descripcion,
/// incluyeRutina, incluyeDieta, horario.
class EntrenadoresRepositoryImpl implements EntrenadoresRepository {
  EntrenadoresRepositoryImpl(this._db);

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _coleccion =>
      _db.collection('entrenadores');

  @override
  Stream<List<Entrenador>> observar() {
    return _coleccion.orderBy('nombre').snapshots().map(
          (datos) => datos.docs
              .map(_desdeDoc)
              .whereType<Entrenador>()
              .toList(),
        );
  }

  /// Si el id está vacío crea un entrenador nuevo; si no, reemplaza el existente.
  @override
  Future<void> guardar(Entrenador entrenador) async {
    final datos = {
      'nombre': entrenador.nombre,
      'especialidad': entrenador.especialidad,
      'anios': entrenador.anios,
      'telefono': entrenador.telefono,
      'descripcion': entrenador.descripcion,
      'incluyeRutina': entrenador.incluyeRutina,
      'incluyeDieta': entrenador.incluyeDieta,
      'horario': entrenador.horario,
    };
    try {
      if (entrenador.id.isEmpty) {
        await _coleccion.add(datos);
      } else {
        await _coleccion.doc(entrenador.id).set(datos);
      }
    } on FirebaseException catch (e) {
      throw Falla(e.code);
    }
  }

  @override
  Future<void> borrar(String id) async {
    try {
      await _coleccion.doc(id).delete();
    } on FirebaseException catch (e) {
      throw Falla(e.code);
    }
  }

  /// Devuelve null si el documento está incompleto o tiene valores inválidos.
  Entrenador? _desdeDoc(QueryDocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data();
    final nombre = d['nombre'];
    final especialidad = d['especialidad'];
    final anios = (d['anios'] as num?)?.toInt();
    final telefono = d['telefono'];
    if (nombre is! String ||
        especialidad is! String ||
        anios == null ||
        telefono is! String) {
      return null;
    }
    return Entrenador(
      id: doc.id,
      nombre: nombre,
      especialidad: especialidad,
      anios: anios,
      telefono: telefono,
      descripcion: (d['descripcion'] as String?) ?? '',
      incluyeRutina: d['incluyeRutina'] == true,
      incluyeDieta: d['incluyeDieta'] == true,
      horario: (d['horario'] as String?) ?? '',
    );
  }
}
