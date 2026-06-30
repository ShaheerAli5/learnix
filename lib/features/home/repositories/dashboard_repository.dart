import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/api_client.dart';

class DashboardRepository {
  DashboardRepository(this._apiClient);
  final ApiClient _apiClient;

  Future<Map<String, dynamic>> getDashboardData() async {
    final response = await _apiClient.get<Map<String, dynamic>>('/dashboard');
    return response.data!['data'] as Map<String, dynamic>;
  }
}

final dashboardRepositoryProvider = Provider<DashboardRepository>((ref) {
  return DashboardRepository(ref.watch(apiClientProvider));
});

final dashboardDataProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  return ref.watch(dashboardRepositoryProvider).getDashboardData();
});
