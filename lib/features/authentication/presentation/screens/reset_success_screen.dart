import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:learnix/core/constants/app_colors.dart';
import 'package:learnix/core/constants/app_dimensions.dart';
import 'package:learnix/core/routes/route_names.dart';
import 'package:learnix/core/utils/responsive_utils.dart';
import 'package:learnix/core/widgets/app_outlined_button.dart';
import 'package:learnix/l10n/app_localizations.dart';

/// Success confirmation after password reset.
class ResetSuccessScreen extends StatelessWidget {
  const ResetSuccessScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: ResponsiveUtils.pagePadding(context),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: ResponsiveUtils.contentWidth(context),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      color: AppColors.success.withValues(alpha: 0.12),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.check_circle_rounded,
                      size: 72,
                      color: AppColors.success,
                    ),
                  ),
                  const SizedBox(height: AppDimensions.spacing3xl),
                  Text(
                    l10n.success,
                    style: textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppDimensions.spacingMd),
                  Text(
                    l10n.passwordResetSuccess,
                    style: textTheme.bodyLarge?.copyWith(
                      color: AppColors.textSecondary,
                      height: 1.5,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppDimensions.spacing3xl),
                  GradientButton(
                    label: l10n.continueText,
                    icon: Icons.login_rounded,
                    onPressed: () => context.go(RouteNames.login),
                  ),
                  const SizedBox(height: AppDimensions.spacingMd),
                  TextButton(
                    onPressed: () => context.go(RouteNames.login),
                    child: Text(l10n.backToLogin),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
