import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/routes/route_names.dart';
import '../../../../l10n/app_localizations.dart';

/// Main app shell with bottom navigation and contextual FAB.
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

    return Scaffold(
      body: navigationShell,
      floatingActionButton: _AnimatedShellFab(
        currentIndex: currentIndex,
        onAction: () => _handleFabAction(context, currentIndex),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      bottomNavigationBar: NavigationBar(
        height: AppDimensions.bottomNavHeight,
        selectedIndex: currentIndex,
        onDestinationSelected: (index) => navigationShell.goBranch(
          index,
          initialLocation: index == currentIndex,
        ),
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.home_outlined),
            selectedIcon: const Icon(Icons.home_rounded),
            label: l10n.home,
          ),
          NavigationDestination(
            icon: const Icon(Icons.chat_bubble_outline_rounded),
            selectedIcon: const Icon(Icons.chat_bubble_rounded),
            label: l10n.chat,
          ),
          NavigationDestination(
            icon: const Icon(Icons.note_alt_outlined),
            selectedIcon: const Icon(Icons.note_alt_rounded),
            label: l10n.notes,
          ),
          NavigationDestination(
            icon: const Icon(Icons.calendar_today_outlined),
            selectedIcon: const Icon(Icons.calendar_today_rounded),
            label: l10n.planner,
          ),
          NavigationDestination(
            icon: const Icon(Icons.person_outline_rounded),
            selectedIcon: const Icon(Icons.person_rounded),
            label: l10n.profile,
          ),
        ],
      ),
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
      duration: const Duration(milliseconds: 250),
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeInCubic,
      transitionBuilder: (child, animation) {
        return ScaleTransition(
          scale: animation,
          child: FadeTransition(opacity: animation, child: child),
        );
      },
      child: FloatingActionButton.extended(
        key: ValueKey(currentIndex),
        onPressed: onAction,
        icon: Icon(config.icon),
        label: Text(config.label),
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
