import 'rol.dart';

/// El usuario con la sesión iniciada.
class Usuario {
  const Usuario({
    required this.id,
    required this.nombre,
    required this.correo,
    this.rol = Rol.usuario,
    this.premium = false,
    this.edad,
    this.alturaCm,
    this.pesoKg,
  });

  final String id;
  final String nombre;
  final String correo;
  final Rol rol;
  final bool premium;

  /// Datos corporales. Son null mientras la persona no los haya guardado.
  final int? edad;
  final int? alturaCm;
  final double? pesoKg;

  bool get esAdmin => rol == Rol.admin;
}