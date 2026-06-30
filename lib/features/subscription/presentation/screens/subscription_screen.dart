import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:learnix/l10n/app_localizations.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/utils/extensions.dart';
import '../../../../core/widgets/app_bar_widget.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/feedback_widgets.dart';
import '../../../../core/widgets/primary_button.dart';

enum _PlanType { monthly, yearly }

const _features = [
  _FeatureRow('Unlimited AI chat', free: false, premium: true),
  _FeatureRow('Document scanning & OCR', free: true, premium: true),
  _FeatureRow('Quiz generation', free: '5/month', premium: true),
  _FeatureRow('Flashcard decks', free: '3 decks', premium: true),
  _FeatureRow('PDF AI assistant', free: false, premium: true),
  _FeatureRow('Study planner & Pomodoro', free: true, premium: true),
  _FeatureRow('Offline access', free: false, premium: true),
  _FeatureRow('Priority support', free: false, premium: true),
];

class _FeatureRow {
  const _FeatureRow(this.name, {required this.free, required this.premium});

  final String name;
  final dynamic free;
  final dynamic premium;
}

/// Subscription plans with feature comparison.
class SubscriptionScreen extends ConsumerStatefulWidget {
  const SubscriptionScreen({super.key});

  @override
  ConsumerState<SubscriptionScreen> createState() => _SubscriptionScreenState();
}

class _SubscriptionScreenState extends ConsumerState<SubscriptionScreen> {
  _PlanType _selectedPlan = _PlanType.yearly;

  void _subscribe() {
    FeedbackManager.showSuccess(
      context,
      title: 'Subscription Successful',
      message: 'Welcome to Learnix Premium! All features are now unlocked.',
      onConfirm: () => context.pop(),
    );
  }

  void _restore() {
    FeedbackManager.showSuccess(
      context,
      title: 'Purchase Restored',
      message: 'Your previous subscription has been restored.',
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: LearnixAppBar(title: l10n.subscription, showBack: true),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppDimensions.spacingLg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.all(AppDimensions.spacingXl),
              decoration: BoxDecoration(
                gradient: AppColors.primaryGradient,
                borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
              ),
              child: Column(
                children: [
                  const Icon(Icons.workspace_premium, size: 48, color: Colors.white),
                  const SizedBox(height: AppDimensions.spacingMd),
                  Text(
                    l10n.premium,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  const SizedBox(height: AppDimensions.spacingSm),
                  Text(
                    'Unlock the full power of AI-assisted learning',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Colors.white70,
                        ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppDimensions.spacingXl),
            Row(
              children: [
                Expanded(
                  child: _PlanCard(
                    title: l10n.monthlyPlan,
                    price: '\$9.99',
                    period: '/month',
                    selected: _selectedPlan == _PlanType.monthly,
                    onTap: () => setState(() => _selectedPlan = _PlanType.monthly),
                  ),
                ),
                const SizedBox(width: AppDimensions.spacingMd),
                Expanded(
                  child: _PlanCard(
                    title: l10n.yearlyPlan,
                    price: '\$59.99',
                    period: '/year',
                    badge: 'Save 50%',
                    selected: _selectedPlan == _PlanType.yearly,
                    onTap: () => setState(() => _selectedPlan = _PlanType.yearly),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppDimensions.spacingXxl),
            Text(
              'Feature comparison',
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
            const SizedBox(height: AppDimensions.spacingMd),
            AppCard(
              padding: const EdgeInsets.all(AppDimensions.spacingMd),
              child: Column(
                children: [
                  Row(
                    children: [
                      const Expanded(flex: 2, child: SizedBox.shrink()),
                      Expanded(
                        child: Text(
                          'Free',
                          style: Theme.of(context).textTheme.labelLarge?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                      Expanded(
                        child: Text(
                          l10n.premium,
                          style: Theme.of(context).textTheme.labelLarge?.copyWith(
                                fontWeight: FontWeight.w600,
                                color: AppColors.primary,
                              ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: AppDimensions.spacingXl),
                  ..._features.map(
                    (f) => Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: AppDimensions.spacingSm,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            flex: 2,
                            child: Text(
                              f.name,
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          ),
                          Expanded(
                            child: Center(child: _FeatureCell(value: f.free)),
                          ),
                          Expanded(
                            child: Center(child: _FeatureCell(value: f.premium)),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppDimensions.spacingXxl),
            PrimaryButton(
              label: l10n.subscribe,
              icon: Icons.lock_open_outlined,
              onPressed: _subscribe,
            ),
            const SizedBox(height: AppDimensions.spacingMd),
            TextButton(
              onPressed: _restore,
              child: Text(l10n.restorePurchase),
            ),
          ],
        ),
      ),
    );
  }
}

class _PlanCard extends StatelessWidget {
  const _PlanCard({
    required this.title,
    required this.price,
    required this.period,
    required this.selected,
    required this.onTap,
    this.badge,
  });

  final String title;
  final String price;
  final String period;
  final bool selected;
  final VoidCallback onTap;
  final String? badge;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected
          ? AppColors.primary.withValues(alpha: 0.08)
          : Theme.of(context).cardColor,
      borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
        child: Container(
          padding: const EdgeInsets.all(AppDimensions.spacingLg),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
            border: Border.all(
              color: selected ? AppColors.primary : Theme.of(context).dividerColor,
              width: selected ? 2 : 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (badge != null)
                Container(
                  margin: const EdgeInsets.only(bottom: AppDimensions.spacingSm),
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppDimensions.spacingSm,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.success,
                    borderRadius: BorderRadius.circular(AppDimensions.radiusXs),
                  ),
                  child: Text(
                    badge!,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              Text(
                title,
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
              ),
              const SizedBox(height: AppDimensions.spacingSm),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    price,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: selected ? AppColors.primary : null,
                        ),
                  ),
                  Text(
                    period,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                  ),
                ],
              ),
              if (selected) ...[
                const SizedBox(height: AppDimensions.spacingSm),
                const Icon(Icons.check_circle, color: AppColors.primary, size: 20),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _FeatureCell extends StatelessWidget {
  const _FeatureCell({required this.value});

  final dynamic value;

  @override
  Widget build(BuildContext context) {
    if (value == true) {
      return const Icon(Icons.check, color: AppColors.success, size: 20);
    }
    if (value == false) {
      return Icon(Icons.close, color: AppColors.textSecondary.withValues(alpha: 0.5), size: 20);
    }
    return Text(
      '$value',
      style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: AppColors.textSecondary,
          ),
      textAlign: TextAlign.center,
    );
  }
}
