import '../entities/dia_plan.dart';
import '../repositories/plan_repository.dart';

class GuardarPlan {
  const GuardarPlan(this._repositorio);

  final PlanRepository _repositorio;

  Future<void> call(List<DiaPlan> plan) => _repositorio.guardar(plan);
}
