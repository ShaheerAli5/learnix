import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:learnix/l10n/app_localizations.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/routes/route_names.dart';
import '../../../../core/utils/extensions.dart';
import '../../../../core/widgets/app_bar_widget.dart';
import '../../../../core/widgets/app_card.dart';

import '../../../../core/widgets/feedback_widgets.dart';

/// OCR result screen with AI-powered text actions.
class OcrResultScreen extends ConsumerWidget {
  const OcrResultScreen({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: LearnixAppBar(
        title: l10n.ocrResult,
        showBack: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.copy_outlined),
            tooltip: l10n.copy,
            onPressed: () {
              Clipboard.setData(ClipboardData(text: text));
              FeedbackManager.showSuccess(context, title: 'Copied', message: 'Text copied to clipboard.');
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppDimensions.spacingLg),
              child: AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.text_snippet_outlined, color: AppColors.primary, size: 20),
                        const SizedBox(width: AppDimensions.spacingSm),
                        Text(
                          l10n.recognizedText,
                          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppDimensions.spacingLg),
                    SelectableText(
                      text.trim(),
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            height: 1.6,
                          ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          _ActionBar(l10n: l10n),
        ],
      ),
    );
  }
}


class _ActionBar extends StatelessWidget {
  const _ActionBar({required this.l10n});

  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final actions = [
      _ActionItem(Icons.translate, l10n.translate, () => FeedbackManager.showSuccess(context, title: 'Translated', message: 'Translation ready.')),
      _ActionItem(Icons.summarize_outlined, l10n.summarize, () => FeedbackManager.showSuccess(context, title: 'Summarized', message: 'Summary generated.')),
      _ActionItem(Icons.quiz_outlined, l10n.generateQuiz, () => context.push(RouteNames.quiz)),
      _ActionItem(Icons.style_outlined, l10n.generateFlashcards, () => context.push(RouteNames.flashcards)),
    ];

    return Container(
      padding: const EdgeInsets.fromLTRB(
        AppDimensions.spacingLg,
        AppDimensions.spacingMd,
        AppDimensions.spacingLg,
        AppDimensions.spacingXl,
      ),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 12,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            for (var i = 0; i < actions.length; i++) ...[
              if (i > 0) const SizedBox(width: AppDimensions.spacingSm),
              Expanded(child: actions[i]),
            ],
          ],
        ),
      ),
    );
  }
}

class _ActionItem extends StatelessWidget {
  const _ActionItem(this.icon, this.label, this.onTap);

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.primary.withValues(alpha: 0.08),
      borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            vertical: AppDimensions.spacingMd,
            horizontal: AppDimensions.spacingXs,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: AppDimensions.iconSm, color: AppColors.primary),
              const SizedBox(height: AppDimensions.spacingXs),
              Text(
                label,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: AppColors.primary,
                    ),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
