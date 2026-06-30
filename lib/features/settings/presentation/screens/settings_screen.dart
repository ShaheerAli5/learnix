import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:learnix/l10n/app_localizations.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/routes/route_names.dart';
import '../../../../core/theme/theme_provider.dart';
import '../../../../core/widgets/app_bar_widget.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/feedback_widgets.dart';
import '../../../../core/widgets/dialogs.dart';

/// App settings with theme toggle and preferences.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final themeMode = ref.watch(themeModeProvider);

    return Scaffold(
      appBar: LearnixAppBar(title: l10n.settings, showBack: true),
      body: ListView(
        padding: const EdgeInsets.all(AppDimensions.spacingLg),
        children: [
          Text(
            l10n.theme,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
          const SizedBox(height: AppDimensions.spacingMd),
          AppCard(
            padding: const EdgeInsets.all(AppDimensions.spacingMd),
            child: Column(
              children: [
                _ThemeTile(
                  icon: Icons.light_mode_outlined,
                  label: l10n.lightTheme,
                  selected: themeMode == AppThemeMode.light,
                  onTap: () {
                    ref.read(themeModeProvider.notifier).setThemeMode(AppThemeMode.light);
                    FeedbackManager.showSuccess(context, title: 'Theme Updated', message: 'Switched to Light Mode.');
                  },
                ),
                const Divider(height: 1),
                _ThemeTile(
                  icon: Icons.dark_mode_outlined,
                  label: l10n.darkTheme,
                  selected: themeMode == AppThemeMode.dark,
                  onTap: () {
                    ref.read(themeModeProvider.notifier).setThemeMode(AppThemeMode.dark);
                    FeedbackManager.showSuccess(context, title: 'Theme Updated', message: 'Switched to Dark Mode.');
                  },
                ),
                const Divider(height: 1),
                _ThemeTile(
                  icon: Icons.brightness_auto_outlined,
                  label: l10n.systemTheme,
                  selected: themeMode == AppThemeMode.system,
                  onTap: () {
                    ref.read(themeModeProvider.notifier).setThemeMode(AppThemeMode.system);
                    FeedbackManager.showSuccess(context, title: 'Theme Updated', message: 'Switched to System Default.');
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: AppDimensions.spacingXl),
          _SettingsSection(
            title: l10n.settings,
            items: [
              _SettingsItem(
                icon: Icons.language_outlined,
                label: l10n.language,
                trailing: 'English',
                onTap: () => FeedbackManager.showSuccess(context, title: 'Language Changed'),
              ),
              _SettingsItem(
                icon: Icons.security_outlined,
                label: l10n.security,
                onTap: () => FeedbackManager.showSuccess(context, title: 'Security Settings Saved'),
              ),
              _SettingsItem(
                icon: Icons.notifications_outlined,
                label: l10n.notifications,
                onTap: () => context.push(RouteNames.notifications),
              ),
              _SettingsItem(
                icon: Icons.workspace_premium_outlined,
                label: l10n.subscription,
                onTap: () => context.push(RouteNames.subscription),
              ),
            ],
          ),
          const SizedBox(height: AppDimensions.spacingLg),
          _SettingsSection(
            title: l10n.about,
            items: [
              _SettingsItem(
                icon: Icons.privacy_tip_outlined,
                label: l10n.privacy,
                onTap: () {},
              ),
              _SettingsItem(
                icon: Icons.description_outlined,
                label: l10n.terms,
                onTap: () {},
              ),
              _SettingsItem(
                icon: Icons.star_outline,
                label: l10n.rateApp,
                onTap: () => FeedbackManager.showSuccess(context, title: 'Thank You!', message: 'We appreciate your feedback.'),
              ),
              _SettingsItem(
                icon: Icons.share_outlined,
                label: l10n.shareApp,
                onTap: () {},
              ),
              _SettingsItem(
                icon: Icons.support_agent_outlined,
                label: l10n.contactSupport,
                onTap: () => FeedbackManager.showSuccess(context, title: 'Request Sent', message: 'Support will contact you soon.'),
              ),
              _SettingsItem(
                icon: Icons.info_outline,
                label: l10n.about,
                onTap: () => context.push(RouteNames.about),
              ),
              _SettingsItem(
                icon: Icons.history_outlined,
                label: l10n.appVersion,
                trailing: '1.0.0',
                onTap: () {},
              ),
            ],
          ),
          const SizedBox(height: AppDimensions.spacingLg),
          AppCard(
            padding: EdgeInsets.zero,
            child: ListTile(
              leading: const Icon(Icons.delete_forever_outlined, color: AppColors.error),
              title: Text(
                l10n.deleteAccount,
                style: const TextStyle(color: AppColors.error),
              ),
              onTap: () {
                FeedbackManager.showWarning(
                  context,
                  title: 'Delete Account?',
                  message: 'This action cannot be undone. All your data will be permanently removed.',
                  confirmLabel: 'Delete',
                  onConfirm: () {
                    FeedbackManager.showSuccess(context, title: 'Account Deleted');
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _ThemeTile extends StatelessWidget {
  const _ThemeTile({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: selected ? AppColors.primary : null),
      title: Text(
        label,
        style: TextStyle(
          fontWeight: selected ? FontWeight.w600 : null,
          color: selected ? AppColors.primary : null,
        ),
      ),
      trailing: selected
          ? const Icon(Icons.check_circle, color: AppColors.primary)
          : null,
      onTap: onTap,
    );
  }
}

class _SettingsSection extends StatelessWidget {
  const _SettingsSection({required this.title, required this.items});

  final String title;
  final List<_SettingsItem> items;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
        ),
        const SizedBox(height: AppDimensions.spacingMd),
        AppCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              for (var i = 0; i < items.length; i++) ...[
                if (i > 0) const Divider(height: 1),
                ListTile(
                  leading: Icon(items[i].icon),
                  title: Text(items[i].label),
                  trailing: items[i].trailing != null
                      ? Text(
                          items[i].trailing!,
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: AppColors.textSecondary,
                              ),
                        )
                      : const Icon(Icons.chevron_right, size: 20),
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

class _SettingsItem {
  const _SettingsItem({
    required this.icon,
    required this.label,
    required this.onTap,
    this.trailing,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final String? trailing;
}
