import '../entities/dia_plan.dart';
import '../repositories/plan_repository.dart';

class ObservarPlan {
  const ObservarPlan(this._repositorio);

  final PlanRepository _repositorio;

  Stream<List<DiaPlan>> call() => _repositorio.observar();
}
