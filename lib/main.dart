import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import 'data/repositories/auth_repository_impl.dart';
import 'data/repositories/clima_repository_impl.dart';
import 'data/repositories/ejercicios_repository_impl.dart';
import 'data/repositories/entrenadores_repository_impl.dart';
import 'data/repositories/entrenamientos_repository_impl.dart';
import 'data/repositories/membresia_repository_impl.dart';
import 'data/repositories/perfil_repository_impl.dart';
import 'data/repositories/plan_repository_impl.dart';
import 'domain/entities/usuario.dart';
import 'domain/use_cases/activar_premium.dart';
import 'domain/use_cases/borrar_ejercicio.dart';
import 'domain/use_cases/borrar_entrenador.dart';
import 'domain/use_cases/cerrar_sesion.dart';
import 'domain/use_cases/guardar_datos_corporales.dart';
import 'domain/use_cases/guardar_ejercicio.dart';
import 'domain/use_cases/guardar_entrenador.dart';
import 'domain/use_cases/guardar_plan.dart';
import 'domain/use_cases/iniciar_sesion.dart';
import 'domain/use_cases/obtener_clima.dart';
import 'domain/use_cases/observar_ejercicios.dart';
import 'domain/use_cases/observar_entrenadores.dart';
import 'domain/use_cases/observar_entrenamientos.dart';
import 'domain/use_cases/observar_plan.dart';
import 'domain/use_cases/observar_sesion.dart';
import 'domain/use_cases/registrar_entrenamiento.dart';
import 'domain/use_cases/registrar_usuario.dart';
import 'firebase_options.dart';
import 'presentation/admin/admin_ejercicios_pantalla.dart';
import 'presentation/admin/admin_entrenadores_pantalla.dart';
import 'presentation/admin/panel_admin_pantalla.dart';
import 'presentation/auth/puerta_sesion.dart';
import 'presentation/auth/view_models/login_view_model.dart';
import 'presentation/auth/view_models/registro_view_model.dart';
import 'presentation/auth/view_models/sesion_view_model.dart';
import 'presentation/entrenadores/entrenadores_pantalla.dart';
import 'presentation/entrenar/rutina_pantalla.dart';
import 'presentation/inicio/inicio_pantalla.dart';
import 'presentation/inicio/principal_pantalla.dart';
import 'presentation/perfil/perfil_pantalla.dart';
import 'presentation/plan/plan_pantalla.dart';
import 'presentation/premium/hazte_premium_pantalla.dart';
import 'presentation/tema/tema_gym_track.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // 1. Herramientas externas
  final auth = FirebaseAuth.instance;
  final db = FirebaseFirestore.instance;
  final clienteHttp = http.Client();

  // 2. Repositorios (reciben las herramientas)
  final authRepo = AuthRepositoryImpl(auth, db);
  final ejerciciosRepo = EjerciciosRepositoryImpl(db);
  final planRepo = PlanRepositoryImpl(db, auth);
  final entrenadoresRepo = EntrenadoresRepositoryImpl(db);
  final entrenamientosRepo = EntrenamientosRepositoryImpl(db, auth);
  final perfilRepo = PerfilRepositoryImpl(db, auth);
  final membresiaRepo = MembresiaRepositoryImpl(db, auth);
  final climaRepo = ClimaRepositoryImpl(clienteHttp);

  // 3. Casos de uso (reciben los repositorios)
  final observarEjercicios = ObservarEjercicios(ejerciciosRepo);
  final guardarEjercicio = GuardarEjercicio(ejerciciosRepo);
  final borrarEjercicio = BorrarEjercicio(ejerciciosRepo);
  final observarPlan = ObservarPlan(planRepo);
  final guardarPlan = GuardarPlan(planRepo);
  final observarEntrenadores = ObservarEntrenadores(entrenadoresRepo);
  final guardarEntrenador = GuardarEntrenador(entrenadoresRepo);
  final borrarEntrenador = BorrarEntrenador(entrenadoresRepo);
  final observarEntrenamientos = ObservarEntrenamientos(entrenamientosRepo);
  final registrarEntrenamiento = RegistrarEntrenamiento(entrenamientosRepo);
  final guardarDatosCorporales = GuardarDatosCorporales(perfilRepo);
  final activarPremium = ActivarPremium(membresiaRepo);
  final obtenerClima = ObtenerClima(climaRepo);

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
      inicio: InicioPantalla(
        usuario: usuario,
        obtenerClima: obtenerClima,
        entrenadores: () => EntrenadoresPantalla(
          observarEntrenadores: observarEntrenadores,
          esPremium: usuario.premium,
        ),
      ),
      entrenar: RutinaPantalla(
        observarEjercicios: observarEjercicios,
        observarPlan: observarPlan,
        observarEntrenamientos: observarEntrenamientos,
        registrarEntrenamiento: registrarEntrenamiento,
      ),
      premium: HaztePremiumPantalla(
        activarPremium: activarPremium,
        esPremium: usuario.premium,
      ),
      perfil: PerfilPantalla(
        usuario: usuario,
        alCerrarSesion: sesion.cerrarSesion,
        guardarDatos: guardarDatosCorporales,
      ),
      admin: usuario.esAdmin
          ? PanelAdminPantalla(
              ejercicios: () => AdminEjerciciosPantalla(
                observarEjercicios: observarEjercicios,
                guardarEjercicio: guardarEjercicio,
                borrarEjercicio: borrarEjercicio,
              ),
              entrenadores: () => AdminEntrenadoresPantalla(
                observarEntrenadores: observarEntrenadores,
                guardarEntrenador: guardarEntrenador,
                borrarEntrenador: borrarEntrenador,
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
      // La pantalla de rutina y el menú abren el plan con esta ruta.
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