// id vacío ('') significa "entrenador nuevo".
// telefono y horario llegan en null cuando el usuario no es premium.
class Entrenador {
  const Entrenador({
    required this.id,
    required this.nombre,
    required this.especialidad,
    required this.aniosExperiencia,
    required this.descripcion,
    required this.incluyeRutina,
    required this.incluyeDieta,
    this.telefono,
    this.horario,
  });

  final String id;
  final String nombre;
  final String especialidad;
  final int aniosExperiencia;
  final String descripcion;
  final bool incluyeRutina;
  final bool incluyeDieta;
  final String? telefono;
  final String? horario;
}