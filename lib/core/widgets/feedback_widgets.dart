import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

import '../constants/app_colors.dart';
import '../constants/app_dimensions.dart';

enum FeedbackType { success, error, warning, info }

class FeedbackManager {
  static void showSuccess(
    BuildContext context, {
    required String title,
    String? message,
    VoidCallback? onConfirm,
    bool autoClose = true,
  }) {
    _showPopup(
      context,
      type: FeedbackType.success,
      title: title,
      message: message,
      onConfirm: onConfirm,
      autoClose: autoClose,
    );
  }

  static void showError(
    BuildContext context, {
    required String title,
    String? message,
    VoidCallback? onConfirm,
  }) {
    _showPopup(
      context,
      type: FeedbackType.error,
      title: title,
      message: message,
      onConfirm: onConfirm,
      autoClose: false,
    );
  }

  static void showWarning(
    BuildContext context, {
    required String title,
    String? message,
    String? confirmLabel,
    String? cancelLabel,
    required VoidCallback onConfirm,
  }) {
    showDialog(
      context: context,
      builder: (context) => _FeedbackDialog(
        type: FeedbackType.warning,
        title: title,
        message: message,
        confirmLabel: confirmLabel ?? 'Confirm',
        cancelLabel: cancelLabel ?? 'Cancel',
        onConfirm: () {
          Navigator.pop(context);
          onConfirm();
        },
      ),
    );
  }

  static void _showPopup(
    BuildContext context, {
    required FeedbackType type,
    required String title,
    String? message,
    VoidCallback? onConfirm,
    required bool autoClose,
  }) {
    showDialog(
      context: context,
      builder: (context) {
        if (autoClose) {
          Future.delayed(const Duration(seconds: 3), () {
            if (Navigator.canPop(context)) {
              Navigator.pop(context);
              onConfirm?.call();
            }
          });
        }
        return _FeedbackDialog(
          type: type,
          title: title,
          message: message,
          onConfirm: onConfirm != null ? () {
            Navigator.pop(context);
            onConfirm();
          } : null,
        );
      },
    );
  }

  static void showLoading(BuildContext context, {String? message}) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => PopScope(
        canPop: false,
        child: Center(
          child: Container(
            padding: const EdgeInsets.all(AppDimensions.spacingXl),
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const CircularProgressIndicator(),
                if (message != null) ...[
                  const SizedBox(height: AppDimensions.spacingMd),
                  Text(message, style: Theme.of(context).textTheme.bodyMedium),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  static void hideLoading(BuildContext context) {
    if (Navigator.canPop(context)) {
      Navigator.pop(context);
    }
  }
}

class _FeedbackDialog extends StatelessWidget {
  const _FeedbackDialog({
    required this.type,
    required this.title,
    this.message,
    this.onConfirm,
    this.confirmLabel,
    this.cancelLabel,
  });

  final FeedbackType type;
  final String title;
  final String? message;
  final VoidCallback? onConfirm;
  final String? confirmLabel;
  final String? cancelLabel;

  @override
  Widget build(BuildContext context) {
    final color = _getColor();
    final icon = _getIcon();

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppDimensions.radiusXl)),
      backgroundColor: Colors.transparent,
      child: Container(
        padding: const EdgeInsets.all(AppDimensions.spacingXl),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(AppDimensions.radiusXl),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(AppDimensions.spacingLg),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 48),
            ),
            const SizedBox(height: AppDimensions.spacingXl),
            Text(
              title,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.5,
                  ),
              textAlign: TextAlign.center,
            ),
            if (message != null) ...[
              const SizedBox(height: AppDimensions.spacingMd),
              Text(
                message!,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.textSecondary,
                      height: 1.5,
                    ),
                textAlign: TextAlign.center,
              ),
            ],
            const SizedBox(height: AppDimensions.spacingXxl),
            if (onConfirm != null || cancelLabel != null)
              Row(
                children: [
                  if (cancelLabel != null)
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(context),
                        child: Text(cancelLabel!),
                      ),
                    ),
                  if (cancelLabel != null && onConfirm != null)
                    const SizedBox(width: AppDimensions.spacingMd),
                  if (onConfirm != null)
                    Expanded(
                      child: FilledButton(
                        onPressed: onConfirm,
                        style: FilledButton.styleFrom(
                          backgroundColor: color,
                          foregroundColor: Colors.white,
                        ),
                        child: Text(confirmLabel ?? 'OK'),
                      ),
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Color _getColor() {
    return switch (type) {
      FeedbackType.success => AppColors.success,
      FeedbackType.error => AppColors.error,
      FeedbackType.warning => AppColors.warning,
      FeedbackType.info => AppColors.primary,
    };
  }

  IconData _getIcon() {
    return switch (type) {
      FeedbackType.success => Icons.check_circle_rounded,
      FeedbackType.error => Icons.error_rounded,
      FeedbackType.warning => Icons.warning_rounded,
      FeedbackType.info => Icons.info_rounded,
    };
  }
}
