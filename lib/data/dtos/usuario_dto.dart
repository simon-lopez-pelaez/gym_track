import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/rol.dart';
import '../../domain/entities/usuario.dart';

/// Lee el documento usuarios/{uid} de Firestore y lo convierte en Usuario.
class UsuarioDto {
  const UsuarioDto({
    required this.id,
    required this.nombre,
    required this.correo,
    required this.rol,
    required this.premium,
    this.edad,
    this.alturaCm,
    this.pesoKg,
  });

  UsuarioDto.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc)
      : id = doc.id,
        nombre = doc.data()?['nombre'] as String? ?? '',
        correo = doc.data()?['correo'] as String? ?? '',
        rol = doc.data()?['rol'] as String? ?? 'usuario',
        premium = doc.data()?['premium'] as bool? ?? false,
        edad = (doc.data()?['edad'] as num?)?.toInt(),
        alturaCm = (doc.data()?['alturaCm'] as num?)?.toInt(),
        pesoKg = (doc.data()?['pesoKg'] as num?)?.toDouble();

  final String id;
  final String nombre;
  final String correo;
  final String rol;
  final bool premium;
  final int? edad;
  final int? alturaCm;
  final double? pesoKg;

  Usuario aEntidad() {
    return Usuario(
      id: id,
      nombre: nombre,
      correo: correo,
      rol: rol == 'admin' ? Rol.admin : Rol.usuario,
      premium: premium,
      edad: edad,
      alturaCm: alturaCm,
      pesoKg: pesoKg,
    );
  }
}