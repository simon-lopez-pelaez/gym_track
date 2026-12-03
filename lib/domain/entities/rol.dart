enum Rol {
  usuario('Usuario'),
  admin('Administrador');

  const Rol(this.etiqueta);

  final String etiqueta;
}