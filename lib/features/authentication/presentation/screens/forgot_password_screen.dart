import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:learnix/core/constants/app_colors.dart';
import 'package:learnix/core/constants/app_dimensions.dart';
import 'package:learnix/core/routes/route_names.dart';
import 'package:learnix/core/utils/extensions.dart';
import 'package:learnix/core/utils/responsive_utils.dart';
import 'package:learnix/core/utils/validators.dart';
import 'package:learnix/core/widgets/app_text_field.dart';
import 'package:learnix/core/widgets/primary_button.dart';
import 'package:learnix/core/widgets/feedback_widgets.dart';
import 'package:learnix/features/authentication/providers/auth_provider.dart';
import 'package:learnix/l10n/app_localizations.dart';

/// Forgot password screen — sends verification code to email.
class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  ConsumerState<ForgotPasswordScreen> createState() =>
      _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  bool _isSending = false;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _sendCode() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSending = true);
    final email = _emailController.text.trim();

    try {
      await ref.read(authRepositoryProvider).sendPasswordReset(email);
      if (mounted) {
        FeedbackManager.showSuccess(
          context,
          title: 'Code Sent',
          message: 'A verification code has been sent to your email.',
          onConfirm: () => context.push(
            '${RouteNames.otpVerification}?email=${Uri.encodeComponent(email)}',
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        FeedbackManager.showError(
          context,
          title: 'Error',
          message: e.toString(),
        );
      }
    } finally {
      if (mounted) setState(() => _isSending = false);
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
              child: Form(
                key: _formKey,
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
                      l10n.forgotPassword,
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
                    const SizedBox(height: AppDimensions.spacing3xl),
                    AppTextField(
                      controller: _emailController,
                      label: l10n.email,
                      hint: 'you@example.com',
                      keyboardType: TextInputType.emailAddress,
                      prefixIcon: const Icon(Icons.email_outlined),
                      validator: Validators.email,
                    ),
                    const SizedBox(height: AppDimensions.spacingXxl),
                    PrimaryButton(
                      label: l10n.sendCode,
                      isLoading: _isSending,
                      onPressed: _sendCode,
                    ),
                    const SizedBox(height: AppDimensions.spacingLg),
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
      ),
    );
  }
}
