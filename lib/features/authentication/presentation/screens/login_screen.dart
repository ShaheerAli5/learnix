import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:learnix/core/constants/app_colors.dart';
import 'package:learnix/core/constants/app_dimensions.dart';
import 'package:learnix/core/routes/route_names.dart';
import 'package:learnix/core/utils/extensions.dart';
import 'package:learnix/core/utils/responsive_utils.dart';
import 'package:learnix/core/utils/validators.dart';
import 'package:learnix/core/widgets/app_outlined_button.dart';
import 'package:learnix/core/widgets/app_text_field.dart';
import 'package:learnix/core/widgets/primary_button.dart';
import 'package:learnix/features/authentication/providers/auth_provider.dart';
import 'package:learnix/l10n/app_localizations.dart';

/// Login screen with email/password and social sign-in options.
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _rememberMe = false;
  bool _obscurePassword = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;

    try {
      await ref.read(authProvider.notifier).login(
            _emailController.text.trim(),
            _passwordController.text,
            rememberMe: _rememberMe,
          );
    } catch (_) {
      if (mounted) {
        context.showSnack(
          AppLocalizations.of(context)!.somethingWentWrong,
          isError: true,
        );
      }
    }
  }

  void _socialLogin(String provider) {
    context.showSnack('$provider sign-in coming soon');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isLoading = ref.watch(authProvider.select((s) => s.isLoading));
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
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
                    _AuthHeader(
                      title: l10n.welcomeBack,
                      subtitle: l10n.appTagline,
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
                    const SizedBox(height: AppDimensions.spacingLg),
                    AppTextField(
                      controller: _passwordController,
                      label: l10n.password,
                      hint: '••••••••',
                      obscureText: _obscurePassword,
                      prefixIcon: const Icon(Icons.lock_outline),
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscurePassword
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                        ),
                        onPressed: () => setState(
                          () => _obscurePassword = !_obscurePassword,
                        ),
                      ),
                      validator: Validators.password,
                    ),
                    const SizedBox(height: AppDimensions.spacingMd),
                    Row(
                      children: [
                        SizedBox(
                          height: 40,
                          child: Checkbox(
                            value: _rememberMe,
                            onChanged: (v) =>
                                setState(() => _rememberMe = v ?? false),
                            activeColor: AppColors.primary,
                            shape: RoundedRectangleBorder(
                              borderRadius:
                                  BorderRadius.circular(AppDimensions.radiusXs),
                            ),
                          ),
                        ),
                        Text(
                          l10n.rememberMe,
                          style: textTheme.bodyMedium,
                        ),
                        const Spacer(),
                        TextButton(
                          onPressed: () =>
                              context.push(RouteNames.forgotPassword),
                          child: Text(l10n.forgotPassword),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppDimensions.spacingXl),
                    PrimaryButton(
                      label: l10n.login,
                      isLoading: isLoading,
                      onPressed: _login,
                    ),
                    const SizedBox(height: AppDimensions.spacingXxl),
                    Row(
                      children: [
                        const Expanded(child: Divider()),
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppDimensions.spacingLg,
                          ),
                          child: Text(
                            'or',
                            style: textTheme.bodySmall?.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                        const Expanded(child: Divider()),
                      ],
                    ),
                    const SizedBox(height: AppDimensions.spacingXxl),
                    AppOutlinedButton(
                      label: l10n.signInWithGoogle,
                      icon: Icons.g_mobiledata_rounded,
                      onPressed: isLoading
                          ? null
                          : () => _socialLogin('Google'),
                    ),
                    const SizedBox(height: AppDimensions.spacingMd),
                    AppOutlinedButton(
                      label: l10n.signInWithApple,
                      icon: Icons.apple,
                      onPressed: isLoading
                          ? null
                          : () => _socialLogin('Apple'),
                    ),
                    const SizedBox(height: AppDimensions.spacingXxl),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          l10n.dontHaveAccount,
                          style: textTheme.bodyMedium?.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                        TextButton(
                          onPressed: () => context.push(RouteNames.register),
                          child: Text(l10n.register),
                        ),
                      ],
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

class _AuthHeader extends StatelessWidget {
  const _AuthHeader({
    required this.title,
    required this.subtitle,
  });

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      children: [
        Container(
          width: 72,
          height: 72,
          decoration: BoxDecoration(
            gradient: AppColors.primaryGradient,
            borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.25),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: const Center(
            child: Text(
              'L',
              style: TextStyle(
                fontSize: 36,
                fontWeight: FontWeight.w800,
                color: Colors.white,
              ),
            ),
          ),
        ),
        const SizedBox(height: AppDimensions.spacingXl),
        Text(
          title,
          style: textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: AppDimensions.spacingSm),
        Text(
          subtitle,
          style: textTheme.bodyMedium?.copyWith(
            color: AppColors.textSecondary,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}
