import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../data/repositories/ejercicios_repository_impl.dart';
import '../../data/repositories/entrenadores_repository_impl.dart';
import '../../data/repositories/plan_repository_impl.dart';
import '../../domain/use_cases/borrar_ejercicio.dart';
import '../../domain/use_cases/borrar_entrenador.dart';
import '../../domain/use_cases/guardar_ejercicio.dart';
import '../../domain/use_cases/guardar_entrenador.dart';
import '../../domain/use_cases/guardar_plan.dart';
import '../../domain/use_cases/observar_ejercicios.dart';
import '../../domain/use_cases/observar_entrenadores.dart';
import '../../domain/use_cases/observar_plan.dart';
import '../admin/admin_ejercicios_pantalla.dart';
import '../admin/admin_entrenadores_pantalla.dart';
import '../entrenar/rutina_pantalla.dart';
import '../plan/plan_pantalla.dart';

/// Lista de accesos a las pantallas de entrenamiento (rutina, plan y admin).
/// Se puede poner dentro de PrincipalPantalla. Arma sus propios repositorios
/// de Firestore, así que solo necesita la instancia de [FirebaseFirestore].
class AccesosEntrenamiento extends StatefulWidget {
  const AccesosEntrenamiento({
    super.key,
    required this.db,
    this.mostrarAdmin = false,
  });

  final FirebaseFirestore db;

  /// Muestra los accesos de administración. Quien integre decide la condición.
  final bool mostrarAdmin;

  @override
  State<AccesosEntrenamiento> createState() => _AccesosEntrenamientoState();
}

class _AccesosEntrenamientoState extends State<AccesosEntrenamiento> {
  late final _ejercicios = EjerciciosRepositoryImpl(widget.db);
  late final _plan = PlanRepositoryImpl(widget.db, FirebaseAuth.instance);
  late final _entrenadores = EntrenadoresRepositoryImpl(widget.db);

  void _abrir(Widget pantalla) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => pantalla),
    );
  }

  void _abrirPlan() => _abrir(
        PlanPantalla(
          observarPlan: ObservarPlan(_plan),
          guardarPlan: GuardarPlan(_plan),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return ListView(
      children: [
        _Acceso(
          titulo: 'Rutina de hoy',
          icono: Icons.fitness_center,
          alTocar: () => _abrir(
            RutinaPantalla(
              observarEjercicios: ObservarEjercicios(_ejercicios),
              observarPlan: ObservarPlan(_plan),
              alConfigurarPlan: _abrirPlan,
            ),
          ),
        ),
        const SizedBox(height: 12),
        _Acceso(
          titulo: 'Mi plan semanal',
          icono: Icons.calendar_month,
          alTocar: _abrirPlan,
        ),
        if (widget.mostrarAdmin) ...[
          const SizedBox(height: 12),
          _Acceso(
            titulo: 'Administrar ejercicios',
            icono: Icons.edit_note,
            alTocar: () => _abrir(
              AdminEjerciciosPantalla(
                observarEjercicios: ObservarEjercicios(_ejercicios),
                guardarEjercicio: GuardarEjercicio(_ejercicios),
                borrarEjercicio: BorrarEjercicio(_ejercicios),
              ),
            ),
          ),
          const SizedBox(height: 12),
          _Acceso(
            titulo: 'Administrar entrenadores',
            icono: Icons.person,
            alTocar: () => _abrir(
              AdminEntrenadoresPantalla(
                observarEntrenadores: ObservarEntrenadores(_entrenadores),
                guardarEntrenador: GuardarEntrenador(_entrenadores),
                borrarEntrenador: BorrarEntrenador(_entrenadores),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _Acceso extends StatelessWidget {
  const _Acceso({
    required this.titulo,
    required this.icono,
    required this.alTocar,
  });

  final String titulo;
  final IconData icono;
  final VoidCallback alTocar;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: Icon(icono, color: Theme.of(context).colorScheme.primary),
        title: Text(titulo),
        trailing: const Icon(Icons.chevron_right),
        onTap: alTocar,
      ),
    );
  }
}
