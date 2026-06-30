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
import 'package:learnix/core/widgets/feedback_widgets.dart';
import 'package:learnix/features/authentication/providers/auth_provider.dart';
import 'package:learnix/l10n/app_localizations.dart';

/// Premium Login screen with elegant design and glassmorphism touches.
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
      if (mounted) {
        FeedbackManager.showSuccess(
          context,
          title: AppLocalizations.of(context)!.loginSuccessful,
          message: 'Welcome back to Learnix!',
          onConfirm: () => context.go(RouteNames.home),
        );
      }
    } catch (e) {
      if (mounted) {
        FeedbackManager.showError(
          context,
          title: 'Login Failed',
          message: e.toString(),
        );
      }
    }
  }

  Future<void> _socialLogin(String provider) async {
    if (provider == 'Google') {
      try {
        await ref.read(authProvider.notifier).googleSignIn();
        if (mounted) {
          FeedbackManager.showSuccess(
            context,
            title: 'Login Successful',
            message: 'Successfully logged in with Google.',
            onConfirm: () => context.go(RouteNames.home),
          );
        }
      } catch (e) {
        if (mounted) {
          FeedbackManager.showError(
            context,
            title: 'Google Login Failed',
            message: e.toString(),
          );
        }
      }
    } else {
      context.showSnack('$provider sign-in coming soon');
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isLoading = ref.watch(authProvider.select((s) => s.isLoading));
    final textTheme = Theme.of(context).textTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: Stack(
        children: [
          // Background decorative blobs
          Positioned(
            top: -150,
            left: -100,
            child: Container(
              width: 400,
              height: 400,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.primary.withValues(alpha: 0.05),
              ),
            ),
          ),
          Positioned(
            bottom: -100,
            right: -100,
            child: Container(
              width: 350,
              height: 350,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.secondary.withValues(alpha: 0.05),
              ),
            ),
          ),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: EdgeInsets.symmetric(
                  horizontal: ResponsiveUtils.pagePadding(context).left,
                  vertical: AppDimensions.spacingXxl,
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
                        const SizedBox(height: AppDimensions.spacing4xl),
                        AppTextField(
                          controller: _emailController,
                          label: l10n.email,
                          hint: 'you@example.com',
                          keyboardType: TextInputType.emailAddress,
                          prefixIcon: const Icon(Icons.alternate_email_rounded),
                          validator: Validators.email,
                        ),
                        const SizedBox(height: AppDimensions.spacingLg),
                        AppTextField(
                          controller: _passwordController,
                          label: l10n.password,
                          hint: '••••••••',
                          obscureText: _obscurePassword,
                          prefixIcon: const Icon(Icons.lock_outline_rounded),
                          suffixIcon: IconButton(
                            icon: Icon(
                              _obscurePassword
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined,
                              size: 20,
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
                              width: 24,
                              height: 24,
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
                            const SizedBox(width: AppDimensions.spacingSm),
                            GestureDetector(
                              onTap: () => setState(() => _rememberMe = !_rememberMe),
                              child: Text(
                                l10n.rememberMe,
                                style: textTheme.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                            const Spacer(),
                            TextButton(
                              onPressed: () =>
                                  context.push(RouteNames.forgotPassword),
                              child: Text(
                                l10n.forgotPassword,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.primary,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppDimensions.spacingXl),
                        PrimaryButton(
                          label: l10n.login,
                          isLoading: isLoading,
                          onPressed: isLoading ? null : _login,
                        ),
                        const SizedBox(height: AppDimensions.spacingXxl),
                        Row(
                          children: [
                            Expanded(child: Divider(color: isDark ? AppColors.dividerDark : AppColors.divider)),
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppDimensions.spacingLg,
                              ),
                              child: Text(
                                'or continue with',
                                style: textTheme.bodySmall?.copyWith(
                                  color: AppColors.textSecondary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            Expanded(child: Divider(color: isDark ? AppColors.dividerDark : AppColors.divider)),
                          ],
                        ),
                        const SizedBox(height: AppDimensions.spacingXxl),
                        Row(
                          children: [
                            Expanded(
                              child: _SocialButton(
                                label: 'Google',
                                icon: Icons.g_mobiledata_rounded,
                                onPressed: isLoading ? null : () => _socialLogin('Google'),
                              ),
                            ),
                            const SizedBox(width: AppDimensions.spacingMd),
                            Expanded(
                              child: _SocialButton(
                                label: 'Apple',
                                icon: Icons.apple_rounded,
                                onPressed: isLoading ? null : () => _socialLogin('Apple'),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppDimensions.spacing4xl),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              l10n.dontHaveAccount,
                              style: textTheme.bodyMedium?.copyWith(
                                color: AppColors.textSecondary,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            TextButton(
                              onPressed: () => context.push(RouteNames.register),
                              child: Text(
                                l10n.register,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.primary,
                                ),
                              ),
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
        ],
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
          width: 86,
          height: 86,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.15),
                blurRadius: 20,
                offset: const Offset(0, 8),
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
        const SizedBox(height: AppDimensions.spacingXxl),
        Text(
          title,
          style: textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.w900,
            letterSpacing: -1,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          subtitle,
          style: textTheme.bodyLarge?.copyWith(
            color: AppColors.textSecondary,
            fontWeight: FontWeight.w500,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

class _SocialButton extends StatelessWidget {
  const _SocialButton({
    required this.label,
    required this.icon,
    required this.onPressed,
  });

  final String label;
  final IconData icon;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 16),
        side: BorderSide(
          color: isDark ? AppColors.dividerDark : AppColors.divider,
          width: 1.5,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
        ),
        backgroundColor: isDark ? AppColors.surfaceDark : Colors.white,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 28, color: isDark ? Colors.white : Colors.black87),
          const SizedBox(width: 8),
          Text(
            label,
            style: TextStyle(
              color: isDark ? Colors.white : Colors.black87,
              fontWeight: FontWeight.w700,
              fontSize: 15,
            ),
          ),
        ],
      ),
    );
  }
}
