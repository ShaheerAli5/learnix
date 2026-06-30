import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:learnix/l10n/app_localizations.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/routes/route_names.dart';
import '../../../../core/widgets/app_bar_widget.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/dialogs.dart';
import '../../../../core/widgets/profile_avatar.dart';
import '../../../authentication/providers/auth_provider.dart';

/// User profile with stats and navigation menu.
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  Future<void> _logout(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await AppDialog.showConfirm(
      context,
      title: l10n.logout,
      message: l10n.logoutConfirm,
      confirmLabel: l10n.yes,
      cancelLabel: l10n.no,
    );
    if (confirmed == true) {
      await ref.read(authProvider.notifier).logout();
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final user = ref.watch(authProvider).user;
    final name = user?.fullName ?? 'Learner';
    final email = user?.email ?? 'user@learnix.app';
    final isPremium = user?.isPremium ?? false;

    return Scaffold(
      appBar: LearnixAppBar(
        title: l10n.profile,
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () => context.push(RouteNames.notifications),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppDimensions.spacingLg),
        child: Column(
          children: [
            AppCard(
              child: Column(
                children: [
                  ProfileAvatar(
                    name: name,
                    imageUrl: user?.avatarUrl,
                    size: AppDimensions.avatarLg,
                    onTap: () => context.push(RouteNames.editProfile),
                  ),
                  const SizedBox(height: AppDimensions.spacingMd),
                  Text(
                    name,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  const SizedBox(height: AppDimensions.spacingXs),
                  Text(
                    email,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                  ),
                  if (isPremium) ...[
                    const SizedBox(height: AppDimensions.spacingMd),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppDimensions.spacingMd,
                        vertical: AppDimensions.spacingXs,
                      ),
                      decoration: BoxDecoration(
                        gradient: AppColors.primaryGradient,
                        borderRadius:
                            BorderRadius.circular(AppDimensions.radiusFull),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.workspace_premium, size: 16, color: Colors.white),
                          const SizedBox(width: 4),
                          Text(
                            l10n.premium,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: AppDimensions.spacingLg),
            Row(
              children: [
                Expanded(
                  child: _StatTile(value: '24', label: 'Quizzes', icon: Icons.quiz_outlined),
                ),
                const SizedBox(width: AppDimensions.spacingMd),
                Expanded(
                  child: _StatTile(value: '156', label: 'Cards', icon: Icons.style_outlined),
                ),
                const SizedBox(width: AppDimensions.spacingMd),
                Expanded(
                  child: _StatTile(value: '12', label: 'Streak', icon: Icons.local_fire_department),
                ),
              ],
            ),
            const SizedBox(height: AppDimensions.spacingXl),
            _MenuSection(
              items: [
                _MenuItem(
                  icon: Icons.person_outline,
                  label: l10n.editProfile,
                  onTap: () => context.push(RouteNames.editProfile),
                ),
                _MenuItem(
                  icon: Icons.settings_outlined,
                  label: l10n.settings,
                  onTap: () => context.push(RouteNames.settings),
                ),
                _MenuItem(
                  icon: Icons.workspace_premium_outlined,
                  label: l10n.subscription,
                  onTap: () => context.push(RouteNames.subscription),
                  trailing: isPremium ? l10n.premium : null,
                ),
                _MenuItem(
                  icon: Icons.emoji_events_outlined,
                  label: l10n.achievements,
                  onTap: () {},
                ),
              ],
            ),
            const SizedBox(height: AppDimensions.spacingLg),
            _MenuSection(
              items: [
                _MenuItem(
                  icon: Icons.logout,
                  label: l10n.logout,
                  color: AppColors.error,
                  onTap: () => _logout(context, ref),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.value,
    required this.label,
    required this.icon,
  });

  final String value;
  final String label;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(AppDimensions.spacingMd),
      child: Column(
        children: [
          Icon(icon, color: AppColors.primary, size: AppDimensions.iconMd),
          const SizedBox(height: AppDimensions.spacingSm),
          Text(
            value,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
          ),
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppColors.textSecondary,
                ),
          ),
        ],
      ),
    );
  }
}

class _MenuSection extends StatelessWidget {
  const _MenuSection({required this.items});

  final List<_MenuItem> items;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          for (var i = 0; i < items.length; i++) ...[
            if (i > 0) const Divider(height: 1),
            ListTile(
              leading: Icon(items[i].icon, color: items[i].color),
              title: Text(
                items[i].label,
                style: TextStyle(color: items[i].color),
              ),
              trailing: items[i].trailing != null
                  ? Text(
                      items[i].trailing!,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w600,
                          ),
                    )
                  : const Icon(Icons.chevron_right, size: 20),
              onTap: items[i].onTap,
            ),
          ],
        ],
      ),
    );
  }
}

class _MenuItem {
  const _MenuItem({
    required this.icon,
    required this.label,
    required this.onTap,
    this.color,
    this.trailing,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color? color;
  final String? trailing;
}
