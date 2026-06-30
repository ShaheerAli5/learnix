import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:learnix/core/constants/app_colors.dart';
import 'package:learnix/core/constants/app_dimensions.dart';
import 'package:learnix/core/routes/route_names.dart';
import 'package:learnix/core/utils/extensions.dart';
import 'package:learnix/core/utils/responsive_utils.dart';
import 'package:learnix/core/widgets/otp_field.dart';
import 'package:learnix/core/widgets/primary_button.dart';
import 'package:learnix/core/widgets/feedback_widgets.dart';
import 'package:learnix/features/authentication/providers/auth_provider.dart';
import 'package:learnix/l10n/app_localizations.dart';

/// OTP verification step in the password reset flow.
class OtpVerificationScreen extends ConsumerStatefulWidget {
  const OtpVerificationScreen({
    super.key,
    required this.email,
  });

  final String email;

  @override
  ConsumerState<OtpVerificationScreen> createState() =>
      _OtpVerificationScreenState();
}

class _OtpVerificationScreenState
    extends ConsumerState<OtpVerificationScreen> {
  String _otp = '';
  bool _isVerifying = false;

  Future<void> _verify() async {
    if (_otp.isEmpty) {
      FeedbackManager.showError(context, title: 'OTP Required', message: 'Please enter the verification code.');
      return;
    }

    setState(() => _isVerifying = true);

    try {
      await ref.read(authRepositoryProvider).verifyOtp(widget.email, _otp);
      if (mounted) {
        FeedbackManager.showSuccess(
          context,
          title: 'OTP Verified',
          message: 'You can now set a new password.',
          onConfirm: () => context.push(
            '${RouteNames.resetPassword}?email=${Uri.encodeComponent(widget.email)}',
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        FeedbackManager.showError(
          context,
          title: 'Verification Failed',
          message: e.toString(),
        );
      }
    } finally {
      if (mounted) setState(() => _isVerifying = false);
    }
  }

  Future<void> _resendCode() async {
    if (widget.email.isEmpty) return;

    try {
      await ref.read(authRepositoryProvider).sendPasswordReset(widget.email);
      if (mounted) {
        FeedbackManager.showSuccess(context, title: 'Code Sent', message: 'Check your email for the new code.');
      }
    } catch (e) {
      if (mounted) {
        FeedbackManager.showError(context, title: 'Error', message: e.toString());
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(
              ResponsiveUtils.pagePadding(context).left,
              AppDimensions.spacingXl,
              ResponsiveUtils.pagePadding(context).right,
              AppDimensions.spacingXl,
            ),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: ResponsiveUtils.contentWidth(context),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primary.withValues(alpha: 0.1),
                            blurRadius: 20,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
                        child: Image.asset(
                          'assets/images/logo.png',
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppDimensions.spacingXl),
                  Text(
                    l10n.verifyOtp,
                    style: textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppDimensions.spacingMd),
                  Text(
                    l10n.enterOtp,
                    style: textTheme.bodyMedium?.copyWith(
                      color: AppColors.textSecondary,
                      height: 1.5,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  if (widget.email.isNotEmpty) ...[
                    const SizedBox(height: AppDimensions.spacingSm),
                    Text(
                      widget.email,
                      style: textTheme.bodyMedium?.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                  const SizedBox(height: AppDimensions.spacing3xl),
                  OtpField(
                    onCompleted: (code) {
                      _otp = code;
                      _verify();
                    },
                  ),
                  const SizedBox(height: AppDimensions.spacing3xl),
                  PrimaryButton(
                    label: l10n.verify,
                    isLoading: _isVerifying,
                    onPressed: _verify,
                  ),
                  const SizedBox(height: AppDimensions.spacingLg),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        "Didn't receive the code?",
                        style: textTheme.bodyMedium?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                      TextButton(
                        onPressed: _resendCode,
                        child: Text(l10n.sendCode),
                      ),
                    ],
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
