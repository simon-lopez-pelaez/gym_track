import 'package:flutter/material.dart';

import '../inicio/principal_pantalla.dart';
import 'login_pantalla.dart';
import 'view_models/login_view_model.dart';
import 'view_models/registro_view_model.dart';
import 'view_models/sesion_view_model.dart';

/// Decide qué pantalla mostrar según la sesión:
/// cargando, login (sin sesión) o menú principal (con sesión).
class PuertaSesion extends StatelessWidget {
  const PuertaSesion({
    super.key,
    required this.viewModel,
    required this.crearLogin,
    required this.crearRegistro,
  });

  final SesionViewModel viewModel;
  final LoginViewModel Function() crearLogin;
  final RegistroViewModel Function() crearRegistro;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, _) {
        if (viewModel.cargando) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        final usuario = viewModel.usuario;
        if (usuario == null) {
          return LoginPantalla(
            viewModel: crearLogin(),
            crearRegistro: crearRegistro,
          );
        }
        return PrincipalPantalla(
          usuario: usuario,
          alCerrarSesion: viewModel.cerrarSesion,
        );
      },
    );
  }
}