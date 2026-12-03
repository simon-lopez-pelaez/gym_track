// El orden coincide con DateTime.weekday: DiaSemana.values[weekday - 1].
enum DiaSemana {
  lunes('Lunes'),
  martes('Martes'),
  miercoles('Miércoles'),
  jueves('Jueves'),
  viernes('Viernes'),
  sabado('Sábado'),
  domingo('Domingo');

  const DiaSemana(this.etiqueta);

  final String etiqueta;
}