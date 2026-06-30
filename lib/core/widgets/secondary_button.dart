import 'package:flutter/material.dart';

import '../constants/app_dimensions.dart';

/// Secondary tonal button.
class SecondaryButton extends StatelessWidget {
  const SecondaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: AppDimensions.buttonHeight,
      child: FilledButton.tonal(
        onPressed: onPressed,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[
              Icon(icon, size: AppDimensions.iconSm),
              const SizedBox(width: AppDimensions.spacingSm),
            ],
            Text(label),
          ],
        ),
      ),
    );
  }
}
