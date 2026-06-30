import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/notification_model.dart';
import '../repositories/notification_repository.dart';

class NotificationNotifier extends StateNotifier<AsyncValue<List<NotificationModel>>> {
  NotificationNotifier(this._repository) : super(const AsyncLoading()) {
    fetchNotifications();
  }

  final NotificationRepository _repository;

  Future<void> fetchNotifications() async {
    state = const AsyncLoading();
    try {
      final notifications = await _repository.getNotifications();
      state = AsyncData(notifications);
    } catch (e, st) {
      state = AsyncError(e, st);
    }
  }

  Future<void> markAsRead(String id) async {
    try {
      await _repository.markAsRead(id);
      final currentData = state.value;
      if (currentData != null) {
        state = AsyncData(
          currentData.map((n) => n.id == id ? n.copyWith(isRead: true) : n).toList(),
        );
      }
    } catch (_) {}
  }

  Future<void> markAllAsRead() async {
    try {
      await _repository.markAllAsRead();
      final currentData = state.value;
      if (currentData != null) {
        state = AsyncData(
          currentData.map((n) => n.copyWith(isRead: true)).toList(),
        );
      }
    } catch (_) {}
  }
}

final notificationProvider =
    StateNotifierProvider<NotificationNotifier, AsyncValue<List<NotificationModel>>>((ref) {
  return NotificationNotifier(ref.watch(notificationRepositoryProvider));
});
