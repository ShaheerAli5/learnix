import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:learnix/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/widgets/app_bar_widget.dart';
import '../../../../core/widgets/state_widgets.dart';
import '../../../../core/widgets/shimmer_widgets.dart';
import '../../models/notification_model.dart';
import '../../providers/notification_provider.dart';

import '../../../../core/widgets/feedback_widgets.dart';

enum _NotificationFilter { all, unread, read }

/// Notifications list with read/unread filtering.
class NotificationsScreen extends ConsumerStatefulWidget {
  const NotificationsScreen({super.key});

  @override
  ConsumerState<NotificationsScreen> createState() =>
      _NotificationsScreenState();
}

class _NotificationsScreenState extends ConsumerState<NotificationsScreen> {
  _NotificationFilter _filter = _NotificationFilter.all;

  void _markAllRead() async {
    await ref.read(notificationProvider.notifier).markAllAsRead();
    if (mounted) {
      FeedbackManager.showSuccess(context, title: 'All Caught Up!', message: 'All notifications marked as read.');
    }
  }

  void _toggleRead(String id) {
    ref.read(notificationProvider.notifier).markAsRead(id);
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
    final notificationsAsync = ref.watch(notificationProvider);

    return Scaffold(
      appBar: LearnixAppBar(
        title: l10n.notifications,
        showBack: true,
        actions: [
          notificationsAsync.when(
            data: (notifications) {
              final unreadCount = notifications.where((n) => !n.isRead).length;
              if (unreadCount > 0) {
                return TextButton(
                  onPressed: _markAllRead,
                  child: Text(l10n.markAllRead),
                );
              }
              return const SizedBox.shrink();
            },
            loading: () => const SizedBox.shrink(),
            error: (_, __) => const SizedBox.shrink(),
          ),
        ],
      ),
      body: notificationsAsync.when(
        data: (notifications) {
          final unreadCount = notifications.where((n) => !n.isRead).length;
          final items = switch (_filter) {
            _NotificationFilter.all => notifications,
            _NotificationFilter.unread =>
              notifications.where((n) => !n.isRead).toList(),
            _NotificationFilter.read =>
              notifications.where((n) => n.isRead).toList(),
          };

          return Column(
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
                      count: notifications.length,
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
                      count: notifications.length - unreadCount,
                      selected: _filter == _NotificationFilter.read,
                      onTap: () => setState(() => _filter = _NotificationFilter.read),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: items.isEmpty
                    ? EmptyState(
                        icon: Icons.notifications_off_outlined,
                        title: 'No Notifications',
                        message: _filter == _NotificationFilter.all
                            ? 'You are all caught up! No new notifications.'
                            : 'No notifications found for this filter.',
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
          );
        },
        loading: () => const SkeletonLoader(),
        error: (error, stack) => ErrorState(
          message: error.toString(),
          onRetry: () => ref.read(notificationProvider.notifier).fetchNotifications(),
        ),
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
