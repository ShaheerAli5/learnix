import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/routes/route_names.dart';
import '../../../../l10n/app_localizations.dart';

/// Premium main app shell with custom bottom navigation and contextual FAB.
class MainShellScreen extends ConsumerWidget {
  const MainShellScreen({
    super.key,
    required this.navigationShell,
  });

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final currentIndex = navigationShell.currentIndex;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      extendBody: true,
      body: navigationShell,
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(bottom: 80),
        child: _AnimatedShellFab(
          currentIndex: currentIndex,
          onAction: () => _handleFabAction(context, currentIndex),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      bottomNavigationBar: Container(
        height: AppDimensions.bottomNavHeight + 10,
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 20),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppDimensions.radiusXl),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: Container(
              decoration: BoxDecoration(
                color: isDark 
                    ? AppColors.surfaceDark.withValues(alpha: 0.85)
                    : Colors.white.withValues(alpha: 0.85),
                borderRadius: BorderRadius.circular(AppDimensions.radiusXl),
                border: Border.all(
                  color: isDark 
                      ? AppColors.glassBorder(true)
                      : AppColors.glassBorder(false),
                  width: 1.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.1),
                    blurRadius: 20,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _BottomNavItem(
                    icon: Icons.home_rounded,
                    label: l10n.home,
                    isSelected: currentIndex == 0,
                    onTap: () => _onTabSelected(0),
                  ),
                  _BottomNavItem(
                    icon: Icons.chat_bubble_rounded,
                    label: l10n.chat,
                    isSelected: currentIndex == 1,
                    onTap: () => _onTabSelected(1),
                  ),
                  _BottomNavItem(
                    icon: Icons.note_alt_rounded,
                    label: l10n.notes,
                    isSelected: currentIndex == 2,
                    onTap: () => _onTabSelected(2),
                  ),
                  _BottomNavItem(
                    icon: Icons.calendar_today_rounded,
                    label: l10n.planner,
                    isSelected: currentIndex == 3,
                    onTap: () => _onTabSelected(3),
                  ),
                  _BottomNavItem(
                    icon: Icons.person_rounded,
                    label: l10n.profile,
                    isSelected: currentIndex == 4,
                    onTap: () => _onTabSelected(4),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _onTabSelected(int index) {
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  void _handleFabAction(BuildContext context, int index) {
    switch (index) {
      case 0:
      case 1:
        context.push('${RouteNames.chat}/new');
      case 2:
        context.push(RouteNames.noteEditor);
      case 3:
        context.push(RouteNames.planner);
      case 4:
        context.push(RouteNames.editProfile);
    }
  }
}

class _BottomNavItem extends StatelessWidget {
  const _BottomNavItem({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = isSelected ? AppColors.primary : AppColors.textSecondary;
    
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: color,
              size: 26,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 10,
                fontWeight: isSelected ? FontWeight.w800 : FontWeight.w500,
              ),
            ),
            if (isSelected) ...[
              const SizedBox(height: 4),
              Container(
                width: 4,
                height: 4,
                decoration: const BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                ),
              ),
            ] else ...[
              const SizedBox(height: 8),
            ],
          ],
        ),
      ),
    );
  }
}

class _AnimatedShellFab extends StatelessWidget {
  const _AnimatedShellFab({
    required this.currentIndex,
    required this.onAction,
  });

  final int currentIndex;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final config = _fabConfigForTab(l10n, currentIndex);

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      transitionBuilder: (child, animation) {
        return ScaleTransition(
          scale: animation,
          child: FadeTransition(opacity: animation, child: child),
        );
      },
      child: Container(
        key: ValueKey(currentIndex),
        decoration: BoxDecoration(
          gradient: AppColors.primaryGradient,
          borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.3),
              blurRadius: 15,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: FloatingActionButton.extended(
          onPressed: onAction,
          backgroundColor: Colors.transparent,
          elevation: 0,
          focusElevation: 0,
          hoverElevation: 0,
          highlightElevation: 0,
          icon: Icon(config.icon, color: Colors.white),
          label: Text(
            config.label,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.5,
            ),
          ),
        ),
      ),
    );
  }

  _FabConfig _fabConfigForTab(AppLocalizations l10n, int index) {
    return switch (index) {
      0 || 1 => _FabConfig(Icons.add_comment_rounded, l10n.newChat),
      2 => _FabConfig(Icons.note_add_rounded, l10n.createNote),
      3 => _FabConfig(Icons.timer_outlined, l10n.startTimer),
      _ => _FabConfig(Icons.edit_rounded, l10n.editProfile),
    };
  }
}

class _FabConfig {
  const _FabConfig(this.icon, this.label);

  final IconData icon;
  final String label;
}
