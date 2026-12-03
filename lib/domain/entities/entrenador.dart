class Entrenador {
  const Entrenador({
    required this.id,
    required this.nombre,
    required this.especialidad,
    required this.anios,
    required this.telefono,
    this.descripcion = '',
    this.incluyeRutina = false,
    this.incluyeDieta = false,
    this.horario = '',
  });

  /// Vacío mientras el entrenador todavía no se ha guardado.
  final String id;
  final String nombre;
  final String especialidad;
  final int anios;
  final String telefono;
  final String descripcion;
  final bool incluyeRutina;
  final bool incluyeDieta;
  final String horario;

  Entrenador copyWith({String? id}) => Entrenador(
        id: id ?? this.id,
        nombre: nombre,
        especialidad: especialidad,
        anios: anios,
        telefono: telefono,
        descripcion: descripcion,
        incluyeRutina: incluyeRutina,
        incluyeDieta: incluyeDieta,
        horario: horario,
      );
}
