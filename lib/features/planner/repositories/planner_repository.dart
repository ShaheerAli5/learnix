import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/api_client.dart';
import '../models/planner_model.dart';

class PlannerRepository {
  PlannerRepository(this._apiClient);
  final ApiClient _apiClient;

  Future<List<PlannerTaskModel>> getPlannerTasks() async {
    final response = await _apiClient.get<Map<String, dynamic>>('/planner');
    final data = response.data!['data'] as List;
    return data.map((e) => PlannerTaskModel.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<PlannerTaskModel> createPlannerTask(PlannerTaskModel task) async {
    final response = await _apiClient.post<Map<String, dynamic>>(
      '/planner',
      data: task.toJson()..remove('id'),
    );
    return PlannerTaskModel.fromJson(response.data!['data'] as Map<String, dynamic>);
  }

  Future<PlannerTaskModel> updatePlannerTask(PlannerTaskModel task) async {
    final response = await _apiClient.put<Map<String, dynamic>>(
      '/planner/${task.id}',
      data: task.toJson(),
    );
    return PlannerTaskModel.fromJson(response.data!['data'] as Map<String, dynamic>);
  }

  Future<void> deletePlannerTask(String id) async {
    await _apiClient.delete<void>('/planner/$id');
  }

  Future<Map<String, dynamic>> getStatistics() async {
    final response = await _apiClient.get<Map<String, dynamic>>('/planner/stats');
    return response.data!['data'] as Map<String, dynamic>;
  }
}

final plannerRepositoryProvider = Provider<PlannerRepository>((ref) {
  return PlannerRepository(ref.watch(apiClientProvider));
});
