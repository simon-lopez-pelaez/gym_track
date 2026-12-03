import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/ejercicio.dart';
import '../../domain/failures/falla.dart';
import '../../domain/repositories/ejercicios_repository.dart';
import '../dtos/ejercicio_dto.dart';

class EjerciciosRepositoryImpl implements EjerciciosRepository {
  EjerciciosRepositoryImpl(this._db);

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _coleccion =>
      _db.collection('ejercicios');

  @override
  Stream<List<Ejercicio>> observar() {
    return _coleccion.orderBy('nombre').snapshots().map(
          (datos) => [
            for (final doc in datos.docs) EjercicioDto.fromDoc(doc).aEntidad(),
          ],
        );
  }

  /// Si el id está vacío crea un ejercicio nuevo; si no, reemplaza el existente.
  @override
  Future<void> guardar(Ejercicio ejercicio) async {
    final datos = {
      'nombre': ejercicio.nombre,
      'grupo': ejercicio.grupo.name,
      'lugar': ejercicio.lugar.name,
      'series': ejercicio.series,
      'repeticiones': ejercicio.repeticiones,
      'descripcion': ejercicio.descripcion,
      'consejos': ejercicio.consejos,
    };
    try {
      if (ejercicio.id.isEmpty) {
        await _coleccion.add(datos);
      } else {
        await _coleccion.doc(ejercicio.id).set(datos);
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
}