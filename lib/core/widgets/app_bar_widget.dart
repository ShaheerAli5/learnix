import 'package:flutter/material.dart';

import '../constants/app_dimensions.dart';

/// Custom app bar with optional actions and back button.
class LearnixAppBar extends StatelessWidget implements PreferredSizeWidget {
  const LearnixAppBar({
    super.key,
    this.title,
    this.actions,
    this.leading,
    this.showBack = false,
    this.centerTitle = false,
  });

  final String? title;
  final List<Widget>? actions;
  final Widget? leading;
  final bool showBack;
  final bool centerTitle;

  @override
  Size get preferredSize => const Size.fromHeight(AppDimensions.appBarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: title != null ? Text(title!) : null,
      centerTitle: centerTitle,
      leading: leading ??
          (showBack
              ? IconButton(
                  icon: const Icon(Icons.arrow_back),
                  onPressed: () => Navigator.maybePop(context),
                )
              : null),
      actions: actions,
    );
  }
}

/// Animated floating action button for primary actions.
class LearnixFab extends StatelessWidget {
  const LearnixFab({
    super.key,
    required this.onPressed,
    this.icon = Icons.add,
    this.label,
  });

  final VoidCallback onPressed;
  final IconData icon;
  final String? label;

  @override
  Widget build(BuildContext context) {
    if (label != null) {
      return FloatingActionButton.extended(
        onPressed: onPressed,
        icon: Icon(icon),
        label: Text(label!),
      );
    }
    return FloatingActionButton(onPressed: onPressed, child: Icon(icon));
  }
}
