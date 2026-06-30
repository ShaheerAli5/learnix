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
import '../../../../core/widgets/feedback_widgets.dart';
import '../../../../core/widgets/profile_avatar.dart';
import '../../../../core/widgets/shimmer_widgets.dart';
import '../../../authentication/providers/auth_provider.dart';
import '../../providers/profile_provider.dart';

/// Premium User profile screen with refined design and micro-interactions.
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  Future<void> _logout(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context)!;
    FeedbackManager.showWarning(
      context,
      title: l10n.logout,
      message: l10n.logoutConfirm,
      confirmLabel: l10n.yes,
      cancelLabel: l10n.no,
      onConfirm: () async {
        await ref.read(authProvider.notifier).logout();
        if (context.mounted) {
          FeedbackManager.showSuccess(
            context,
            title: 'Logged Out',
            message: 'Successfully logged out.',
          );
        }
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final user = ref.watch(authProvider).user;
    final name = user?.fullName ?? 'Learner';
    final email = user?.email ?? 'user@learnix.app';
    final isPremium = user?.isPremium ?? false;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final statsAsync = ref.watch(profileStatsProvider);

    return Scaffold(
      appBar: LearnixAppBar(
        title: l10n.profile,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => context.push(RouteNames.settings),
            color: isDark ? Colors.white : AppColors.textPrimary,
          ),
        ],
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(
          horizontal: AppDimensions.spacingLg,
          vertical: AppDimensions.spacingLg,
        ),
        child: Column(
          children: [
            // Profile Card
            AppCard(
              padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 16),
              child: Column(
                children: [
                  Stack(
                    alignment: Alignment.bottomRight,
                    children: [
                      ProfileAvatar(
                        name: name,
                        imageUrl: user?.avatarUrl,
                        size: 100,
                        onTap: () => context.push(RouteNames.editProfile),
                      ),
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: isDark ? AppColors.surfaceDark : Colors.white,
                            width: 3,
                          ),
                        ),
                        child: const Icon(
                          Icons.camera_alt_rounded,
                          size: 16,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppDimensions.spacingLg),
                  Text(
                    name,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w900,
                          letterSpacing: -0.5,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    email,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppColors.textSecondary,
                          fontWeight: FontWeight.w500,
                        ),
                  ),
                  if (isPremium) ...[
                    const SizedBox(height: AppDimensions.spacingLg),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        gradient: AppColors.primaryGradient,
                        borderRadius: BorderRadius.circular(AppDimensions.radiusFull),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primary.withValues(alpha: 0.2),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.workspace_premium_rounded, size: 18, color: Colors.white),
                          const SizedBox(width: 6),
                          Text(
                            l10n.premium.toUpperCase(),
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                              fontSize: 11,
                              letterSpacing: 1,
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
            
            // Stats Row
            statsAsync.when(
              data: (stats) => Row(
                children: [
                  Expanded(
                    child: _StatTile(
                      value: '${stats['quizzesCount'] ?? 0}',
                      label: 'Quizzes',
                      icon: Icons.quiz_rounded,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(width: AppDimensions.spacingMd),
                  Expanded(
                    child: _StatTile(
                      value: '${stats['flashcardsCount'] ?? 0}',
                      label: 'Cards',
                      icon: Icons.style_rounded,
                      color: AppColors.secondary,
                    ),
                  ),
                  const SizedBox(width: AppDimensions.spacingMd),
                  Expanded(
                    child: _StatTile(
                      value: '${stats['streak'] ?? 0}',
                      label: 'Streak',
                      icon: Icons.local_fire_department_rounded,
                      color: AppColors.warning,
                    ),
                  ),
                ],
              ),
              loading: () => const ShimmerBlock(height: 100),
              error: (_, __) => const SizedBox.shrink(),
            ),

            const SizedBox(height: AppDimensions.spacingXl),
            
            // Menu Items
            _MenuSection(
              title: 'Account Settings',
              items: [
                _MenuItem(
                  icon: Icons.person_rounded,
                  label: l10n.editProfile,
                  onTap: () => context.push(RouteNames.editProfile),
                ),
                _MenuItem(
                  icon: Icons.workspace_premium_rounded,
                  label: l10n.subscription,
                  onTap: () => context.push(RouteNames.subscription),
                  trailing: isPremium ? 'Active' : 'Upgrade',
                ),
                _MenuItem(
                  icon: Icons.emoji_events_rounded,
                  label: l10n.achievements,
                  onTap: () {},
                ),
                _MenuItem(
                  icon: Icons.shield_rounded,
                  label: 'Security',
                  onTap: () {},
                ),
              ],
            ),
            const SizedBox(height: AppDimensions.spacingLg),
            _MenuSection(
              title: 'App Support',
              items: [
                _MenuItem(
                  icon: Icons.help_center_rounded,
                  label: 'Help Center',
                  onTap: () {},
                ),
                _MenuItem(
                  icon: Icons.info_rounded,
                  label: l10n.about,
                  onTap: () => context.push(RouteNames.about),
                ),
                _MenuItem(
                  icon: Icons.logout_rounded,
                  label: l10n.logout,
                  color: AppColors.error,
                  onTap: () => _logout(context, ref),
                ),
              ],
            ),
            const SizedBox(height: 100), // Extra space for bottom nav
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
    required this.color,
  });

  final String value;
  final String label;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 8),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.5,
                ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.2,
                ),
          ),
        ],
      ),
    );
  }
}

class _MenuSection extends StatelessWidget {
  const _MenuSection({required this.items, required this.title});

  final String title;
  final List<_MenuItem> items;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 12),
          child: Text(
            title,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.5,
                ),
          ),
        ),
        AppCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              for (var i = 0; i < items.length; i++) ...[
                if (i > 0) 
                  Divider(
                    height: 1, 
                    indent: 56, 
                    color: isDark ? AppColors.dividerDark : AppColors.divider
                  ),
                ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  leading: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: (items[i].color ?? AppColors.primary).withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      items[i].icon, 
                      color: items[i].color ?? AppColors.primary,
                      size: 20,
                    ),
                  ),
                  title: Text(
                    items[i].label,
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: items[i].color ?? (isDark ? Colors.white : AppColors.textPrimary),
                    ),
                  ),
                  trailing: items[i].trailing != null
                      ? Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            items[i].trailing!,
                            style: const TextStyle(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w800,
                              fontSize: 10,
                            ),
                          ),
                        )
                      : const Icon(Icons.chevron_right_rounded, size: 20, color: AppColors.textSecondary),
                  onTap: items[i].onTap,
                ),
              ],
            ],
          ),
        ),
      ],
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
