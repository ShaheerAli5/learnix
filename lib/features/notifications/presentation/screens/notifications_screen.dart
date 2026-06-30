import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:learnix/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/widgets/app_bar_widget.dart';
import '../../models/notification_model.dart';

enum _NotificationFilter { all, unread, read }

final _mockNotifications = [
  NotificationModel(
    id: '1',
    title: 'Study reminder',
    body: 'You have 2 tasks due today. Keep your streak going!',
    createdAt: DateTime(2026, 6, 30, 8, 0),
    type: 'reminder',
  ),
  NotificationModel(
    id: '2',
    title: 'Quiz completed',
    body: 'Great job! You scored 80% on Biology Quiz.',
    createdAt: DateTime(2026, 6, 29, 16, 30),
    isRead: true,
    type: 'achievement',
  ),
  NotificationModel(
    id: '3',
    title: 'New flashcards ready',
    body: 'AI generated 12 flashcards from your scanned notes.',
    createdAt: DateTime(2026, 6, 29, 10, 15),
    type: 'content',
  ),
  NotificationModel(
    id: '4',
    title: 'Premium offer',
    body: 'Unlock unlimited AI chats — 30% off yearly plan this week.',
    createdAt: DateTime(2026, 6, 28, 9, 0),
    isRead: true,
    type: 'promo',
  ),
  NotificationModel(
    id: '5',
    title: 'Pomodoro complete',
    body: 'Focus session finished. Take a 5-minute break.',
    createdAt: DateTime(2026, 6, 28, 14, 45),
    isRead: true,
    type: 'reminder',
  ),
];

/// Notifications list with read/unread filtering.
class NotificationsScreen extends ConsumerStatefulWidget {
  const NotificationsScreen({super.key});

  @override
  ConsumerState<NotificationsScreen> createState() =>
      _NotificationsScreenState();
}

class _NotificationsScreenState extends ConsumerState<NotificationsScreen> {
  _NotificationFilter _filter = _NotificationFilter.all;
  late List<NotificationModel> _notifications = List.of(_mockNotifications);

  List<NotificationModel> get _filtered {
    return switch (_filter) {
      _NotificationFilter.all => _notifications,
      _NotificationFilter.unread =>
        _notifications.where((n) => !n.isRead).toList(),
      _NotificationFilter.read =>
        _notifications.where((n) => n.isRead).toList(),
    };
  }

  void _markAllRead() {
    setState(() {
      _notifications =
          _notifications.map((n) => n.copyWith(isRead: true)).toList();
    });
  }

  void _toggleRead(String id) {
    setState(() {
      _notifications = _notifications
          .map(
            (n) => n.id == id ? n.copyWith(isRead: !n.isRead) : n,
          )
          .toList();
    });
  }

  IconData _iconForType(String type) => switch (type) {
        'reminder' => Icons.notifications_active_outlined,
        'achievement' => Icons.emoji_events_outlined,
        'content' => Icons.auto_awesome_outlined,
        'promo' => Icons.local_offer_outlined,
        _ => Icons.notifications_outlined,
      };

  Color _colorForType(String type) => switch (type) {
        'reminder' => AppColors.primary,
        'achievement' => AppColors.warning,
        'content' => AppColors.secondary,
        'promo' => AppColors.accent,
        _ => AppColors.textSecondary,
      };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final items = _filtered;
    final unreadCount = _notifications.where((n) => !n.isRead).length;

    return Scaffold(
      appBar: LearnixAppBar(
        title: l10n.notifications,
        showBack: true,
        actions: [
          if (unreadCount > 0)
            TextButton(
              onPressed: _markAllRead,
              child: Text(l10n.markAllRead),
            ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppDimensions.spacingLg,
              AppDimensions.spacingMd,
              AppDimensions.spacingLg,
              0,
            ),
            child: Row(
              children: [
                _FilterChip(
                  label: l10n.filterAll,
                  count: _notifications.length,
                  selected: _filter == _NotificationFilter.all,
                  onTap: () => setState(() => _filter = _NotificationFilter.all),
                ),
                const SizedBox(width: AppDimensions.spacingSm),
                _FilterChip(
                  label: l10n.unread,
                  count: unreadCount,
                  selected: _filter == _NotificationFilter.unread,
                  onTap: () =>
                      setState(() => _filter = _NotificationFilter.unread),
                ),
                const SizedBox(width: AppDimensions.spacingSm),
                _FilterChip(
                  label: l10n.read,
                  count: _notifications.length - unreadCount,
                  selected: _filter == _NotificationFilter.read,
                  onTap: () => setState(() => _filter = _NotificationFilter.read),
                ),
              ],
            ),
          ),
          Expanded(
            child: items.isEmpty
                ? Center(
                    child: Text(
                      l10n.emptyStateTitle,
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            color: AppColors.textSecondary,
                          ),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(AppDimensions.spacingLg),
                    itemCount: items.length,
                    separatorBuilder: (_, __) =>
                        const SizedBox(height: AppDimensions.spacingSm),
                    itemBuilder: (context, index) {
                      final notification = items[index];
                      return _NotificationTile(
                        notification: notification,
                        icon: _iconForType(notification.type),
                        color: _colorForType(notification.type),
                        onTap: () => _toggleRead(notification.id),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.count,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final int count;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return FilterChip(
      label: Text('$label ($count)'),
      selected: selected,
      onSelected: (_) => onTap(),
      selectedColor: AppColors.primary.withValues(alpha: 0.15),
      checkmarkColor: AppColors.primary,
    );
  }
}

class _NotificationTile extends StatelessWidget {
  const _NotificationTile({
    required this.notification,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  final NotificationModel notification;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final timeAgo = DateFormat.MMMd().add_jm().format(notification.createdAt);

    return Material(
      color: notification.isRead
          ? Theme.of(context).cardColor
          : AppColors.primary.withValues(alpha: 0.04),
      borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
        child: Container(
          padding: const EdgeInsets.all(AppDimensions.spacingLg),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
            border: Border.all(
              color: notification.isRead
                  ? Theme.of(context).dividerColor
                  : AppColors.primary.withValues(alpha: 0.2),
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(AppDimensions.spacingSm),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
                ),
                child: Icon(icon, color: color, size: AppDimensions.iconMd),
              ),
              const SizedBox(width: AppDimensions.spacingMd),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            notification.title,
                            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                  fontWeight: notification.isRead
                                      ? FontWeight.w500
                                      : FontWeight.w700,
                                ),
                          ),
                        ),
                        if (!notification.isRead)
                          Container(
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(
                              color: AppColors.primary,
                              shape: BoxShape.circle,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: AppDimensions.spacingXs),
                    Text(
                      notification.body,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: AppColors.textSecondary,
                          ),
                    ),
                    const SizedBox(height: AppDimensions.spacingSm),
                    Text(
                      timeAgo,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: AppColors.textSecondary,
                          ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
