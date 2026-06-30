import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/api_client.dart';

class SubscriptionRepository {
  SubscriptionRepository(this._apiClient);
  final ApiClient _apiClient;

  Future<void> upgradeToPremium(String planId) async {
    await _apiClient.post<void>('/subscription/upgrade', data: {'planId': planId});
  }

  Future<Map<String, dynamic>> getSubscriptionStatus() async {
    final response = await _apiClient.get<Map<String, dynamic>>('/subscription/status');
    return response.data!['data'] as Map<String, dynamic>;
  }
}

final subscriptionRepositoryProvider = Provider<SubscriptionRepository>((ref) {
  return SubscriptionRepository(ref.watch(apiClientProvider));
});
