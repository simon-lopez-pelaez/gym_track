import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'data/repositories/auth_repository_impl.dart';
import 'domain/use_cases/cerrar_sesion.dart';
import 'domain/use_cases/iniciar_sesion.dart';
import 'domain/use_cases/observar_sesion.dart';
import 'domain/use_cases/registrar_usuario.dart';
import 'firebase_options.dart';
import 'presentation/auth/puerta_sesion.dart';
import 'presentation/auth/view_models/login_view_model.dart';
import 'presentation/auth/view_models/registro_view_model.dart';
import 'presentation/auth/view_models/sesion_view_model.dart';
import 'presentation/theme/tema_gym.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // Aquí se conectan las piezas: Firebase -> repositorio -> casos de uso -> ViewModel.
  final auth = AuthRepositoryImpl(
    FirebaseAuth.instance,
    FirebaseFirestore.instance,
  );
  final sesion = SesionViewModel(ObservarSesion(auth), CerrarSesion(auth));
  LoginViewModel crearLogin() => LoginViewModel(IniciarSesion(auth));
  RegistroViewModel crearRegistro() =>
      RegistroViewModel(RegistrarUsuario(auth));

  runApp(
    GymTrackApp(
      sesion: sesion,
      crearLogin: crearLogin,
      crearRegistro: crearRegistro,
    ),
  );
}

class GymTrackApp extends StatelessWidget {
  const GymTrackApp({
    super.key,
    required this.sesion,
    required this.crearLogin,
    required this.crearRegistro,
  });

  final SesionViewModel sesion;
  final LoginViewModel Function() crearLogin;
  final RegistroViewModel Function() crearRegistro;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Gym Track',
      theme: TemaGym.claro,
      darkTheme: TemaGym.oscuro,
      themeMode: ThemeMode.dark,
      home: PuertaSesion(
        viewModel: sesion,
        crearLogin: crearLogin,
        crearRegistro: crearRegistro,
      ),
    );
  }
}