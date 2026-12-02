// Vista previa de las pantallas 4, 5, 6 y de administración con repositorios falsos.
//
// Ejecutar con:
//   flutter run -t lib/preview/simon_preview.dart
import 'package:flutter/material.dart';

import '../data/repositories/fake_ejercicios_repository.dart';
import '../data/repositories/fake_entrenadores_repository.dart';
import '../data/repositories/fake_plan_repository.dart';
import '../domain/use_cases/borrar_ejercicio.dart';
import '../domain/use_cases/borrar_entrenador.dart';
import '../domain/use_cases/guardar_ejercicio.dart';
import '../domain/use_cases/guardar_entrenador.dart';
import '../domain/use_cases/guardar_plan.dart';
import '../domain/use_cases/observar_ejercicios.dart';
import '../domain/use_cases/observar_entrenadores.dart';
import '../domain/use_cases/observar_plan.dart';
import '../presentation/admin/admin_ejercicios_pantalla.dart';
import '../presentation/admin/admin_entrenadores_pantalla.dart';
import '../presentation/entrenar/detalle_ejercicio_pantalla.dart';
import '../presentation/entrenar/rutina_pantalla.dart';
import '../presentation/plan/plan_pantalla.dart';
import '../presentation/tema/tema_gym_track.dart';

void main() => runApp(const SimonPreview());

class SimonPreview extends StatefulWidget {
  const SimonPreview({super.key});

  @override
  State<SimonPreview> createState() => _SimonPreviewState();
}

class _SimonPreviewState extends State<SimonPreview> {
  // Repositorios falsos. El plan empieza vacío para ver el estado "sin plan".
  final _ejerciciosRepo = FakeEjerciciosRepository();
  final _planRepo = FakePlanRepository();
  final _entrenadoresRepo = FakeEntrenadoresRepository();

  late final _observarEjercicios = ObservarEjercicios(_ejerciciosRepo);
  late final _guardarEjercicio = GuardarEjercicio(_ejerciciosRepo);
  late final _borrarEjercicio = BorrarEjercicio(_ejerciciosRepo);
  late final _observarPlan = ObservarPlan(_planRepo);
  late final _guardarPlan = GuardarPlan(_planRepo);
  late final _observarEntrenadores = ObservarEntrenadores(_entrenadoresRepo);
  late final _guardarEntrenador = GuardarEntrenador(_entrenadoresRepo);
  late final _borrarEntrenador = BorrarEntrenador(_entrenadoresRepo);

  final ValueNotifier<ThemeMode> _modo = ValueNotifier(ThemeMode.dark);

  @override
  void dispose() {
    _modo.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: _modo,
      builder: (context, modo, _) => MaterialApp(
        title: 'Gym Track · Vista previa',
        debugShowCheckedModeBanner: false,
        theme: TemaGymTrack.claro,
        darkTheme: TemaGymTrack.oscuro,
        themeMode: modo,
        routes: {
          '/': (_) => _Inicio(
                modo: _modo,
                onCargarPlanDeEjemplo: () => _guardarPlan(planDeEjemplo),
                onBorrarPlan: () => _guardarPlan(const []),
              ),
          '/rutina': (_) => RutinaPantalla(
                observarEjercicios: _observarEjercicios,
                observarPlan: _observarPlan,
              ),
          '/plan': (_) => PlanPantalla(
                observarPlan: _observarPlan,
                guardarPlan: _guardarPlan,
              ),
          '/detalle': (_) =>
              DetalleEjercicioPantalla(ejercicio: ejerciciosDeEjemplo.first),
          '/admin/ejercicios': (_) => AdminEjerciciosPantalla(
                observarEjercicios: _observarEjercicios,
                guardarEjercicio: _guardarEjercicio,
                borrarEjercicio: _borrarEjercicio,
              ),
          '/admin/entrenadores': (_) => AdminEntrenadoresPantalla(
                observarEntrenadores: _observarEntrenadores,
                guardarEntrenador: _guardarEntrenador,
                borrarEntrenador: _borrarEntrenador,
              ),
        },
      ),
    );
  }
}

class _Inicio extends StatelessWidget {
  const _Inicio({
    required this.modo,
    required this.onCargarPlanDeEjemplo,
    required this.onBorrarPlan,
  });

  final ValueNotifier<ThemeMode> modo;
  final Future<void> Function() onCargarPlanDeEjemplo;
  final Future<void> Function() onBorrarPlan;

  @override
  Widget build(BuildContext context) {
    final oscuro = modo.value == ThemeMode.dark;

    Widget acceso(String titulo, String ruta, IconData icono) => Card(
          child: ListTile(
            leading: Icon(icono, color: Theme.of(context).colorScheme.primary),
            title: Text(titulo),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.of(context).pushNamed(ruta),
          ),
        );

    Widget accion(String titulo, Future<void> Function() hacer) => Card(
          child: ListTile(
            leading: const Icon(Icons.bolt),
            title: Text(titulo),
            onTap: () async {
              final messenger = ScaffoldMessenger.of(context);
              await hacer();
              messenger.showSnackBar(SnackBar(content: Text(titulo)));
            },
          ),
        );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Gym Track · Vista previa'),
        actions: [
          IconButton(
            tooltip: 'Cambiar tema',
            icon: Icon(oscuro ? Icons.light_mode : Icons.dark_mode),
            onPressed: () =>
                modo.value = oscuro ? ThemeMode.light : ThemeMode.dark,
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          acceso('4 · Rutina de hoy', '/rutina', Icons.fitness_center),
          const SizedBox(height: 12),
          acceso('5 · Detalle de ejercicio', '/detalle', Icons.info_outline),
          const SizedBox(height: 12),
          acceso('6 · Mi plan semanal', '/plan', Icons.calendar_month),
          const SizedBox(height: 12),
          acceso('Admin · Ejercicios', '/admin/ejercicios', Icons.edit_note),
          const SizedBox(height: 12),
          acceso('Admin · Entrenadores', '/admin/entrenadores', Icons.person),
          const SizedBox(height: 24),
          accion('Cargar plan de ejemplo', onCargarPlanDeEjemplo),
          const SizedBox(height: 12),
          accion('Borrar plan (estado sin plan)', onBorrarPlan),
        ],
      ),
    );
  }
}
