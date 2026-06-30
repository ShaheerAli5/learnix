import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:learnix/l10n/app_localizations.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/routes/route_names.dart';
import '../../../../core/utils/extensions.dart';
import '../../../../core/widgets/app_bar_widget.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../core/widgets/state_widgets.dart';
import '../../../../core/widgets/shimmer_widgets.dart';
import '../../providers/flashcard_provider.dart';
import '../../models/flashcard_model.dart';

/// Flashcard list with study mode.
class FlashcardsScreen extends ConsumerWidget {
  const FlashcardsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final flashcardsAsync = ref.watch(flashcardsProvider);

    return Scaffold(
      appBar: LearnixAppBar(
        title: l10n.flashcards,
        showBack: true,
      ),
      body: flashcardsAsync.when(
        data: (flashcards) {
          if (flashcards.isEmpty) {
            return EmptyStateWidget(
              icon: Icons.style_outlined,
              title: 'No Flashcards Yet',
              message: 'Start by creating your first study flashcard.',
              actionLabel: 'Create Flashcard',
              onAction: () {
                // TODO: Navigate to create flashcard screen
              },
            );
          }


          return ListView.separated(
            padding: const EdgeInsets.all(AppDimensions.spacingLg),
            itemCount: flashcards.length,
            separatorBuilder: (_, __) => const SizedBox(height: AppDimensions.spacingMd),
            itemBuilder: (context, index) {
              final flashcard = flashcards[index];

              return AppCard(
                onTap: () => context.push(RouteNames.flashcardStudy),
                child: Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
                      ),
                      child: const Icon(Icons.style_outlined, color: AppColors.primary),
                    ),
                    const SizedBox(width: AppDimensions.spacingMd),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            flashcard.front,
                            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: AppDimensions.spacingXs),
                          Text(
                            flashcard.back,
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: AppColors.textSecondary,
                                ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_right, color: AppColors.textSecondary),
                  ],
                ),
              );
            },
          );
        },
        loading: () => const SkeletonLoader(),
        error: (error, stack) => ErrorState(
          message: error.toString(),
          onRetry: () => ref.refresh(flashcardsProvider),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppDimensions.spacingLg),
          child: PrimaryButton(
            label: l10n.studyMode,
            icon: Icons.school_outlined,
            onPressed: flashcardsAsync.value?.isEmpty ?? true
                ? null
                : () => context.push(RouteNames.flashcardStudy),
          ),
        ),
      ),
    );
  }
}

