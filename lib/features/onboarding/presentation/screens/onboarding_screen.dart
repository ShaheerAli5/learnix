import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:learnix/core/constants/app_colors.dart';
import 'package:learnix/core/constants/app_dimensions.dart';
import 'package:learnix/core/utils/responsive_utils.dart';
import 'package:learnix/core/widgets/app_outlined_button.dart';
import 'package:learnix/core/widgets/primary_button.dart';
import 'package:learnix/core/widgets/feedback_widgets.dart';
import 'package:learnix/features/authentication/providers/auth_provider.dart';
import 'package:learnix/l10n/app_localizations.dart';

class _OnboardingPage {
  const _OnboardingPage({
    required this.icon,
    required this.title,
    required this.description,
    required this.color,
    required this.secondaryColor,
  });

  final IconData icon;
  final String title;
  final String description;
  final Color color;
  final Color secondaryColor;
}

/// Premium three-step onboarding flow with animated transitions and modern UI.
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
          secondaryColor: AppColors.secondary,
        ),
        _OnboardingPage(
          icon: Icons.document_scanner_rounded,
          title: l10n.onboardingTitle2,
          description: l10n.onboardingDesc2,
          color: AppColors.secondary,
          secondaryColor: AppColors.primary,
        ),
        _OnboardingPage(
          icon: Icons.quiz_rounded,
          title: l10n.onboardingTitle3,
          description: l10n.onboardingDesc3,
          color: AppColors.accent,
          secondaryColor: AppColors.primary,
        ),
      ];

  bool get _isLastPage => _currentPage == 2;

  Future<void> _completeOnboarding() async {
    await ref.read(authProvider.notifier).completeOnboarding();
    if (mounted) {
      FeedbackManager.showSuccess(
        context,
        title: 'Welcome to Learnix!',
        message: 'Let\'s start your AI-powered learning journey.',
      );
    }
  }

  void _onSkip() => _completeOnboarding();

  void _onNext(int pageCount) {
    if (_isLastPage) {
      _completeOnboarding();
      return;
    }
    _pageController.nextPage(
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeOutQuart,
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
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.background,
      body: Stack(
        children: [
          // Background Gradient Blobs
          AnimatedPositioned(
            duration: const Duration(milliseconds: 800),
            top: -100,
            right: _currentPage % 2 == 0 ? -100 : 0,
            child: Container(
              width: 400,
              height: 400,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: pages[_currentPage].color.withValues(alpha: 0.05),
              ),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                Align(
                  alignment: Alignment.centerRight,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: TextButton(
                      onPressed: _onSkip,
                      child: Text(
                        l10n.skip,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: PageView.builder(
                    controller: _pageController,
                    itemCount: pages.length,
                    onPageChanged: (index) => setState(() => _currentPage = index),
                    physics: const BouncingScrollPhysics(),
                    itemBuilder: (context, index) {
                      final page = pages[index];
                      return Padding(
                        padding: ResponsiveUtils.pagePadding(context),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            TweenAnimationBuilder<double>(
                              duration: const Duration(milliseconds: 600),
                              tween: Tween(begin: 0.8, end: 1.0),
                              curve: Curves.easeOutBack,
                              builder: (context, value, child) {
                                return Transform.scale(
                                  scale: value,
                                  child: child,
                                );
                              },
                              child: Container(
                                width: 220,
                                height: 220,
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [
                                      page.color.withValues(alpha: 0.1),
                                      page.secondaryColor.withValues(alpha: 0.05),
                                    ],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  ),
                                  borderRadius: BorderRadius.circular(AppDimensions.radiusXl),
                                ),
                                child: Center(
                                  child: Icon(
                                    page.icon,
                                    size: 100,
                                    color: page.color,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: AppDimensions.spacing4xl),
                            Text(
                              page.title,
                              style: textTheme.headlineMedium?.copyWith(
                                fontWeight: FontWeight.w900,
                                letterSpacing: -1,
                                color: AppColors.textPrimary,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: AppDimensions.spacingLg),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 12),
                              child: Text(
                                page.description,
                                style: textTheme.bodyLarge?.copyWith(
                                  color: AppColors.textSecondary,
                                  height: 1.6,
                                  fontSize: 17,
                                  fontWeight: FontWeight.w500,
                                ),
                                textAlign: TextAlign.center,
                              ),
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
                            duration: const Duration(milliseconds: 400),
                            margin: const EdgeInsets.symmetric(
                              horizontal: 4,
                            ),
                            width: isActive ? 32 : 8,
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
                      const SizedBox(height: AppDimensions.spacing3xl),
                      PrimaryButton(
                        label: _isLastPage ? l10n.getStarted : l10n.next,
                        onPressed: () => _onNext(pages.length),
                        icon: Icons.arrow_forward_rounded,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
