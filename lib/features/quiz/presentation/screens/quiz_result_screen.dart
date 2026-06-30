import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:learnix/l10n/app_localizations.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/routes/route_names.dart';
import '../../../../core/utils/extensions.dart';
import '../../../../core/widgets/app_bar_widget.dart';
import '../../../../core/widgets/app_outlined_button.dart';
import '../../../../core/widgets/primary_button.dart';

/// Quiz results with score summary and review actions.
class QuizResultScreen extends ConsumerWidget {
  const QuizResultScreen({super.key});

  int _score(BuildContext context) {
    final extra = GoRouterState.of(context).extra;
    if (extra is int) return extra;
    return 4;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final score = _score(context);
    const total = 5;
    final percentage = (score / total * 100).round();
    final passed = percentage >= 60;

    return Scaffold(
      appBar: LearnixAppBar(title: l10n.quiz, showBack: true),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppDimensions.spacingLg),
        child: Column(
          children: [
            const SizedBox(height: AppDimensions.spacingXl),
            _ScoreRing(percentage: percentage, passed: passed),
            const SizedBox(height: AppDimensions.spacingXl),
            Text(
              l10n.score,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: AppColors.textSecondary,
                  ),
            ),
            const SizedBox(height: AppDimensions.spacingSm),
            Text(
              '$score / $total',
              style: Theme.of(context).textTheme.displaySmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: passed ? AppColors.success : AppColors.warning,
                  ),
            ),
            const SizedBox(height: AppDimensions.spacingSm),
            Text(
              passed ? 'Great job! Keep it up.' : 'Review the material and try again.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.textSecondary,
                  ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppDimensions.spacingXxl),
            _StatRow(
              icon: Icons.check_circle_outline,
              label: 'Correct',
              value: '$score',
              color: AppColors.success,
            ),
            const SizedBox(height: AppDimensions.spacingMd),
            _StatRow(
              icon: Icons.cancel_outlined,
              label: 'Incorrect',
              value: '${total - score}',
              color: AppColors.error,
            ),
            const SizedBox(height: AppDimensions.spacingMd),
            _StatRow(
              icon: Icons.timer_outlined,
              label: 'Time',
              value: '2:45',
              color: AppColors.primary,
            ),
            const SizedBox(height: AppDimensions.spacing3xl),
            PrimaryButton(
              label: l10n.reviewAnswers,
              icon: Icons.fact_check_outlined,
              onPressed: () => context.showSnack(l10n.reviewAnswers),
            ),
            const SizedBox(height: AppDimensions.spacingMd),
            AppOutlinedButton(
              label: l10n.leaderboard,
              icon: Icons.leaderboard_outlined,
              onPressed: () => context.showSnack(l10n.leaderboard),
            ),
            const SizedBox(height: AppDimensions.spacingMd),
            TextButton(
              onPressed: () => context.go(RouteNames.quiz),
              child: Text(l10n.startQuiz),
            ),
          ],
        ),
      ),
    );
  }
}

class _ScoreRing extends StatelessWidget {
  const _ScoreRing({required this.percentage, required this.passed});

  final int percentage;
  final bool passed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 160,
      height: 160,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox(
            width: 160,
            height: 160,
            child: CircularProgressIndicator(
              value: percentage / 100,
              strokeWidth: 10,
              backgroundColor: AppColors.divider,
              color: passed ? AppColors.success : AppColors.warning,
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                passed ? Icons.emoji_events_outlined : Icons.trending_up,
                size: 32,
                color: passed ? AppColors.success : AppColors.warning,
              ),
              const SizedBox(height: AppDimensions.spacingXs),
              Text(
                '$percentage%',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatRow extends StatelessWidget {
  const _StatRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppDimensions.spacingLg),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
        border: Border.all(color: Theme.of(context).dividerColor),
      ),
      child: Row(
        children: [
          Icon(icon, color: color),
          const SizedBox(width: AppDimensions.spacingMd),
          Text(label, style: Theme.of(context).textTheme.bodyLarge),
          const Spacer(),
          Text(
            value,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: color,
                ),
          ),
        ],
      ),
    );
  }
}
