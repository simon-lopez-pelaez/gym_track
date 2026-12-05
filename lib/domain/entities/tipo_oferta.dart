enum TipoOferta {
  rutina('Rutinas'),
  alimentacion('Alimentación'),
  producto('Productos');

  const TipoOferta(this.etiqueta);

  final String etiqueta;
}