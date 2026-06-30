import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:learnix/core/constants/app_colors.dart';
import 'package:learnix/core/constants/app_dimensions.dart';
import 'package:learnix/core/utils/responsive_utils.dart';
import 'package:learnix/core/widgets/app_outlined_button.dart';
import 'package:learnix/core/widgets/primary_button.dart';
import 'package:learnix/features/authentication/providers/auth_provider.dart';
import 'package:learnix/l10n/app_localizations.dart';

class _OnboardingPage {
  const _OnboardingPage({
    required this.icon,
    required this.title,
    required this.description,
    required this.color,
  });

  final IconData icon;
  final String title;
  final String description;
  final Color color;
}

/// Three-step onboarding flow before first login.
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _pageController = PageController();
  int _currentPage = 0;

  List<_OnboardingPage> _pages(AppLocalizations l10n) => [
        _OnboardingPage(
          icon: Icons.auto_awesome_rounded,
          title: l10n.onboardingTitle1,
          description: l10n.onboardingDesc1,
          color: AppColors.primary,
        ),
        _OnboardingPage(
          icon: Icons.document_scanner_outlined,
          title: l10n.onboardingTitle2,
          description: l10n.onboardingDesc2,
          color: AppColors.secondary,
        ),
        _OnboardingPage(
          icon: Icons.quiz_outlined,
          title: l10n.onboardingTitle3,
          description: l10n.onboardingDesc3,
          color: AppColors.accent,
        ),
      ];

  bool get _isLastPage => _currentPage == 2;

  Future<void> _completeOnboarding() async {
    await ref.read(authProvider.notifier).completeOnboarding();
  }

  void _onSkip() => _completeOnboarding();

  void _onNext(int pageCount) {
    if (_isLastPage) {
      _completeOnboarding();
      return;
    }
    _pageController.nextPage(
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeInOut,
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final pages = _pages(l10n);
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: Padding(
                padding: ResponsiveUtils.pagePadding(context).copyWith(
                  top: AppDimensions.spacingSm,
                  bottom: 0,
                ),
                child: TextButton(
                  onPressed: _onSkip,
                  child: Text(l10n.skip),
                ),
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: pages.length,
                onPageChanged: (index) => setState(() => _currentPage = index),
                itemBuilder: (context, index) {
                  final page = pages[index];
                  return Padding(
                    padding: ResponsiveUtils.pagePadding(context),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 160,
                          height: 160,
                          decoration: BoxDecoration(
                            color: page.color.withValues(alpha: 0.12),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            page.icon,
                            size: 72,
                            color: page.color,
                          ),
                        ),
                        const SizedBox(height: AppDimensions.spacing3xl),
                        Text(
                          page.title,
                          style: textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: AppDimensions.spacingLg),
                        Text(
                          page.description,
                          style: textTheme.bodyLarge?.copyWith(
                            color: AppColors.textSecondary,
                            height: 1.5,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: ResponsiveUtils.pagePadding(context).copyWith(
                bottom: AppDimensions.spacingXl,
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(pages.length, (index) {
                      final isActive = index == _currentPage;
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        margin: const EdgeInsets.symmetric(
                          horizontal: AppDimensions.spacingXs,
                        ),
                        width: isActive ? 24 : 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: isActive
                              ? AppColors.primary
                              : AppColors.divider,
                          borderRadius:
                              BorderRadius.circular(AppDimensions.radiusFull),
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: AppDimensions.spacingXxl),
                  if (_isLastPage)
                    GradientButton(
                      label: l10n.getStarted,
                      onPressed: () => _onNext(pages.length),
                      icon: Icons.arrow_forward_rounded,
                    )
                  else
                    PrimaryButton(
                      label: l10n.next,
                      onPressed: () => _onNext(pages.length),
                      icon: Icons.arrow_forward_rounded,
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
