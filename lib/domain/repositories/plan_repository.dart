import '../entities/dia_plan.dart';

abstract class PlanRepository {
  /// Emite el plan guardado. Una lista vacía significa "todavía sin plan".
  Stream<List<DiaPlan>> observar();

  Future<void> guardar(List<DiaPlan> plan);
}
