import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'data/repositories/auth_repository_impl.dart';
import 'data/repositories/clima_repository_impl.dart';
import 'data/repositories/ejercicios_repository_impl.dart';
import 'data/repositories/entrenadores_repository_impl.dart';
import 'data/repositories/entrenamientos_repository_impl.dart';
import 'data/repositories/membresia_repository_impl.dart';
import 'data/repositories/ofertas_repository_impl.dart';
import 'data/repositories/perfil_repository_impl.dart';
import 'data/repositories/plan_repository_impl.dart';
import 'data/repositories/preferencias_repository_impl.dart';
import 'domain/entities/usuario.dart';
import 'domain/use_cases/activar_premium.dart';
import 'domain/use_cases/borrar_ejercicio.dart';
import 'domain/use_cases/borrar_entrenador.dart';
import 'domain/use_cases/borrar_oferta.dart';
import 'domain/use_cases/cerrar_sesion.dart';
import 'domain/use_cases/guardar_datos_corporales.dart';
import 'domain/use_cases/guardar_ejercicio.dart';
import 'domain/use_cases/guardar_entrenador.dart';
import 'domain/use_cases/guardar_oferta.dart';
import 'domain/use_cases/guardar_plan.dart';
import 'domain/use_cases/guardar_tema_oscuro.dart';
import 'domain/use_cases/iniciar_sesion.dart';
import 'domain/use_cases/leer_tema_oscuro.dart';
import 'domain/use_cases/obtener_clima.dart';
import 'domain/use_cases/observar_ejercicios.dart';
import 'domain/use_cases/observar_entrenadores.dart';
import 'domain/use_cases/observar_entrenamientos.dart';
import 'domain/use_cases/observar_ofertas.dart';
import 'domain/use_cases/observar_plan.dart';
import 'domain/use_cases/observar_sesion.dart';
import 'domain/use_cases/registrar_entrenamiento.dart';
import 'domain/use_cases/registrar_usuario.dart';
import 'firebase_options.dart';
import 'presentation/admin/admin_ejercicios_pantalla.dart';
import 'presentation/admin/admin_entrenadores_pantalla.dart';
import 'presentation/admin/admin_ofertas_pantalla.dart';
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
import 'presentation/perfil/view_models/tema_view_model.dart';
import 'presentation/plan/plan_pantalla.dart';
import 'presentation/premium/hazte_premium_pantalla.dart';
import 'presentation/premium/tienda_pantalla.dart';
import 'presentation/tema/tema_gym_track.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // 1. Herramientas externas
  final auth = FirebaseAuth.instance;
  final db = FirebaseFirestore.instance;
  final clienteHttp = http.Client();
  const almacenSeguro = FlutterSecureStorage();
  final preferencias = SharedPreferencesAsync();

  // 2. Repositorios (reciben las herramientas)
  final authRepo = AuthRepositoryImpl(auth, db, almacenSeguro);
  final ejerciciosRepo = EjerciciosRepositoryImpl(db);
  final planRepo = PlanRepositoryImpl(db, auth);
  final entrenadoresRepo = EntrenadoresRepositoryImpl(db);
  final entrenamientosRepo = EntrenamientosRepositoryImpl(db, auth);
  final perfilRepo = PerfilRepositoryImpl(db, auth);
  final membresiaRepo = MembresiaRepositoryImpl(db, auth);
  final ofertasRepo = OfertasRepositoryImpl(db);
  final climaRepo = ClimaRepositoryImpl(clienteHttp);
  final preferenciasRepo = PreferenciasRepositoryImpl(preferencias);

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
  final observarOfertas = ObservarOfertas(ofertasRepo);
  final guardarOferta = GuardarOferta(ofertasRepo);
  final borrarOferta = BorrarOferta(ofertasRepo);
  final obtenerClima = ObtenerClima(climaRepo);

  // 4. ViewModels de la app
  final sesion = SesionViewModel(
    ObservarSesion(authRepo),
    CerrarSesion(authRepo),
  );
  final tema = TemaViewModel(
    LeerTemaOscuro(preferenciasRepo),
    GuardarTemaOscuro(preferenciasRepo),
  );
  await tema.cargar();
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
      premium: TiendaPantalla(
        observarOfertas: observarOfertas,
        esPremium: usuario.premium,
      ),
      perfil: PerfilPantalla(
        usuario: usuario,
        alCerrarSesion: sesion.cerrarSesion,
        guardarDatos: guardarDatosCorporales,
        tema: tema,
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
              ofertas: () => AdminOfertasPantalla(
                observarOfertas: observarOfertas,
                guardarOferta: guardarOferta,
                borrarOferta: borrarOferta,
              ),
            )
          : null,
    );
  }

  runApp(
    ListenableBuilder(
      listenable: tema,
      builder: (context, _) => MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Gym Track',
        theme: TemaGymTrack.claro,
        darkTheme: TemaGymTrack.oscuro,
        themeMode: tema.oscuro ? ThemeMode.dark : ThemeMode.light,
        // Rutas que usan las pantallas de Simón y de Kevin.
        routes: {
          '/plan': (_) => PlanPantalla(
                observarPlan: observarPlan,
                guardarPlan: guardarPlan,
              ),
          '/hazte-premium': (_) => HaztePremiumPantalla(
                activarPremium: activarPremium,
              ),
          '/entrenadores': (_) => EntrenadoresPantalla(
                observarEntrenadores: observarEntrenadores,
                esPremium: sesion.usuario?.premium ?? false,
              ),
        },
        home: PuertaSesion(
          viewModel: sesion,
          crearLogin: crearLogin,
          crearRegistro: crearRegistro,
          construirPrincipal: construirPrincipal,
        ),
      ),
    ),
  );
}