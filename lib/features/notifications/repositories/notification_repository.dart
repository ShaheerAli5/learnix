import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/api_client.dart';
import '../models/notification_model.dart';

class NotificationRepository {
  NotificationRepository(this._apiClient);
  final ApiClient _apiClient;

  Future<List<NotificationModel>> getNotifications() async {
    final response = await _apiClient.get<Map<String, dynamic>>('/notifications');
    final data = response.data!['data'] as List;
    return data.map((e) => NotificationModel.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<void> markAsRead(String id) async {
    await _apiClient.put<void>('/notifications/$id/read');
  }

  Future<void> markAllAsRead() async {
    await _apiClient.put<void>('/notifications/read-all');
  }

  Future<void> deleteNotification(String id) async {
    await _apiClient.delete<void>('/notifications/$id');
  }
}

final notificationRepositoryProvider = Provider<NotificationRepository>((ref) {
  return NotificationRepository(ref.watch(apiClientProvider));
});
