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
  });

  UsuarioDto.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc)
      : id = doc.id,
        nombre = doc.data()?['nombre'] as String? ?? '',
        correo = doc.data()?['correo'] as String? ?? '',
        rol = doc.data()?['rol'] as String? ?? 'usuario',
        premium = doc.data()?['premium'] as bool? ?? false;

  final String id;
  final String nombre;
  final String correo;
  final String rol;
  final bool premium;

  Usuario aEntidad() {
    return Usuario(
      id: id,
      nombre: nombre,
      correo: correo,
      rol: rol == 'admin' ? Rol.admin : Rol.usuario,
      premium: premium,
    );
  }
}