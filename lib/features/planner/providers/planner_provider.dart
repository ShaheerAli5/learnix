import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/planner_model.dart';
import '../repositories/planner_repository.dart';

class PlannerNotifier extends StateNotifier<AsyncValue<List<PlannerTaskModel>>> {
  PlannerNotifier(this._repository) : super(const AsyncLoading()) {
    fetchTasks();
  }

  final PlannerRepository _repository;

  Future<void> fetchTasks() async {
    state = const AsyncLoading();
    try {
      final tasks = await _repository.getPlannerTasks();
      state = AsyncData(tasks);
    } catch (e, st) {
      state = AsyncError(e, st);
    }
  }

  Future<void> toggleTask(String id) async {
    final currentTasks = state.value;
    if (currentTasks == null) return;

    final task = currentTasks.firstWhere((t) => t.id == id);
    final updatedTask = task.copyWith(isCompleted: !task.isCompleted);

    try {
      // Optimistic update
      state = AsyncData(
        currentTasks.map((t) => t.id == id ? updatedTask : t).toList(),
      );
      await _repository.updatePlannerTask(updatedTask);
    } catch (e) {
      // Rollback on error
      state = AsyncData(currentTasks);
    }
  }
}

final plannerProvider =
    StateNotifierProvider<PlannerNotifier, AsyncValue<List<PlannerTaskModel>>>((ref) {
  return PlannerNotifier(ref.watch(plannerRepositoryProvider));
});

final plannerStatsProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  return ref.watch(plannerRepositoryProvider).getStatistics();
});
