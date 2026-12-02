import '../../domain/entities/dia_plan.dart';
import '../../domain/entities/grupo_muscular.dart';
import '../../domain/entities/lugar.dart';
import '../../domain/repositories/plan_repository.dart';
import 'fuente_reactiva.dart';

const List<DiaPlan> planDeEjemplo = [
  DiaPlan(dia: 1, activo: true, grupo: GrupoMuscular.pecho, lugar: Lugar.gimnasio),
  DiaPlan(dia: 2, activo: true, grupo: GrupoMuscular.pierna, lugar: Lugar.casa),
  DiaPlan(dia: 3, activo: true, grupo: GrupoMuscular.espalda, lugar: Lugar.gimnasio),
  DiaPlan(dia: 4, activo: true, grupo: GrupoMuscular.brazo, lugar: Lugar.gimnasio),
  DiaPlan(dia: 5, activo: true, grupo: GrupoMuscular.hombro, lugar: Lugar.gimnasio),
  DiaPlan(dia: 6, activo: true, grupo: GrupoMuscular.abdomen, lugar: Lugar.parque),
  DiaPlan(dia: 7, lugar: Lugar.parque),
];

class FakePlanRepository implements PlanRepository {
  /// Por defecto empieza sin plan (lista vacía), como un usuario nuevo.
  FakePlanRepository({List<DiaPlan> inicial = const []})
      : _fuente = FuenteReactiva<List<DiaPlan>>(List.unmodifiable(inicial));

  final FuenteReactiva<List<DiaPlan>> _fuente;

  @override
  Stream<List<DiaPlan>> observar() => _fuente.stream;

  @override
  Future<void> guardar(List<DiaPlan> plan) async {
    _fuente.valor = List.unmodifiable(plan);
  }
}
