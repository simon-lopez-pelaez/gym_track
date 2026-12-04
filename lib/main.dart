import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'data/repositories/auth_repository_impl.dart';
import 'data/repositories/ejercicios_repository_impl.dart';
import 'data/repositories/plan_repository_impl.dart';
import 'domain/entities/usuario.dart';
import 'domain/use_cases/borrar_ejercicio.dart';
import 'domain/use_cases/cerrar_sesion.dart';
import 'domain/use_cases/guardar_ejercicio.dart';
import 'domain/use_cases/guardar_plan.dart';
import 'domain/use_cases/iniciar_sesion.dart';
import 'domain/use_cases/observar_ejercicios.dart';
import 'domain/use_cases/observar_plan.dart';
import 'domain/use_cases/observar_sesion.dart';
import 'domain/use_cases/registrar_usuario.dart';
import 'firebase_options.dart';
import 'presentation/admin/admin_ejercicios_pantalla.dart';
import 'presentation/admin/panel_admin_pantalla.dart';
import 'presentation/auth/puerta_sesion.dart';
import 'presentation/auth/view_models/login_view_model.dart';
import 'presentation/auth/view_models/registro_view_model.dart';
import 'presentation/auth/view_models/sesion_view_model.dart';
import 'presentation/entrenar/rutina_pantalla.dart';
import 'presentation/inicio/inicio_pantalla.dart';
import 'presentation/inicio/principal_pantalla.dart';
import 'presentation/perfil/perfil_pantalla.dart';
import 'presentation/plan/plan_pantalla.dart';
import 'presentation/tema/tema_gym_track.dart';
import 'presentation/widgets/proximamente_pantalla.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // 1. Herramientas externas
  final auth = FirebaseAuth.instance;
  final db = FirebaseFirestore.instance;

  // 2. Repositorios (reciben las herramientas)
  final authRepo = AuthRepositoryImpl(auth, db);
  final ejerciciosRepo = EjerciciosRepositoryImpl(db);
    final planRepo = PlanRepositoryImpl(db, auth);

  // 3. Casos de uso (reciben los repositorios)
  final observarEjercicios = ObservarEjercicios(ejerciciosRepo);
  final guardarEjercicio = GuardarEjercicio(ejerciciosRepo);
  final borrarEjercicio = BorrarEjercicio(ejerciciosRepo);
  final observarPlan = ObservarPlan(planRepo);
  final guardarPlan = GuardarPlan(planRepo);

  // 4. ViewModel de sesión
  final sesion = SesionViewModel(
    ObservarSesion(authRepo),
    CerrarSesion(authRepo),
  );
  LoginViewModel crearLogin() => LoginViewModel(IniciarSesion(authRepo));
  RegistroViewModel crearRegistro() =>
      RegistroViewModel(RegistrarUsuario(authRepo));

  // 5. Pantallas
  Widget construirPrincipal(Usuario usuario) {
    return PrincipalPantalla(
      inicio: InicioPantalla(usuario: usuario),
      entrenar: RutinaPantalla(
        observarEjercicios: observarEjercicios,
        observarPlan: observarPlan,
      ),
      premium: const ProximamentePantalla(
        titulo: 'Premium',
        icono: Icons.workspace_premium,
      ),
      perfil: PerfilPantalla(
        usuario: usuario,
        alCerrarSesion: sesion.cerrarSesion,
      ),
      admin: usuario.esAdmin
          ? PanelAdminPantalla(
              ejercicios: () => AdminEjerciciosPantalla(
                observarEjercicios: observarEjercicios,
                guardarEjercicio: guardarEjercicio,
                borrarEjercicio: borrarEjercicio,
              ),
            )
          : null,
    );
  }

  runApp(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Gym Track',
      theme: TemaGymTrack.claro,
      darkTheme: TemaGymTrack.oscuro,
      themeMode: ThemeMode.dark,
      // La pantalla de rutina abre el plan con esta ruta.
      routes: {
        '/plan': (_) => PlanPantalla(
              observarPlan: observarPlan,
              guardarPlan: guardarPlan,
            ),
      },
      home: PuertaSesion(
        viewModel: sesion,
        crearLogin: crearLogin,
        crearRegistro: crearRegistro,
        construirPrincipal: construirPrincipal,
      ),
    ),
  );
}