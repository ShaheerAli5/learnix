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

class _FlashcardDeck {
  const _FlashcardDeck({
    required this.id,
    required this.title,
    required this.cardCount,
    required this.color,
    required this.icon,
  });

  final String id;
  final String title;
  final int cardCount;
  final Color color;
  final IconData icon;
}

const _mockDecks = [
  _FlashcardDeck(
    id: 'bio',
    title: 'Biology — Cell Structure',
    cardCount: 24,
    color: AppColors.success,
    icon: Icons.biotech_outlined,
  ),
  _FlashcardDeck(
    id: 'chem',
    title: 'Organic Chemistry',
    cardCount: 18,
    color: AppColors.secondary,
    icon: Icons.science_outlined,
  ),
  _FlashcardDeck(
    id: 'spanish',
    title: 'Spanish Vocabulary',
    cardCount: 42,
    color: AppColors.warning,
    icon: Icons.translate_outlined,
  ),
  _FlashcardDeck(
    id: 'history',
    title: 'World History Facts',
    cardCount: 30,
    color: AppColors.error,
    icon: Icons.history_edu_outlined,
  ),
];

/// Flashcard deck list with shuffle and study mode.
class FlashcardsScreen extends ConsumerStatefulWidget {
  const FlashcardsScreen({super.key});

  @override
  ConsumerState<FlashcardsScreen> createState() => _FlashcardsScreenState();
}

class _FlashcardsScreenState extends ConsumerState<FlashcardsScreen> {
  late List<_FlashcardDeck> _decks = List.of(_mockDecks);
  String? _selectedDeckId;

  void _shuffleDecks() {
    setState(() {
      _decks = List.of(_decks)..shuffle();
    });
    context.showSnack(AppLocalizations.of(context)!.shuffle);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: LearnixAppBar(
        title: l10n.flashcards,
        showBack: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.shuffle),
            tooltip: l10n.shuffle,
            onPressed: _shuffleDecks,
          ),
        ],
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(AppDimensions.spacingLg),
        itemCount: _decks.length,
        separatorBuilder: (_, __) => const SizedBox(height: AppDimensions.spacingMd),
        itemBuilder: (context, index) {
          final deck = _decks[index];
          final isSelected = _selectedDeckId == deck.id;

          return AppCard(
            onTap: () => setState(() => _selectedDeckId = deck.id),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: deck.color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
                  ),
                  child: Icon(deck.icon, color: deck.color),
                ),
                const SizedBox(width: AppDimensions.spacingMd),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        deck.title,
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                      const SizedBox(height: AppDimensions.spacingXs),
                      Text(
                        '${deck.cardCount} cards',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: AppColors.textSecondary,
                            ),
                      ),
                    ],
                  ),
                ),
                if (isSelected)
                  Icon(Icons.check_circle, color: deck.color)
                else
                  Icon(Icons.chevron_right, color: AppColors.textSecondary),
              ],
            ),
          );
        },
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppDimensions.spacingLg),
          child: PrimaryButton(
            label: l10n.studyMode,
            icon: Icons.school_outlined,
            onPressed: _selectedDeckId == null
                ? null
                : () => context.push(RouteNames.flashcardStudy),
          ),
        ),
      ),
    );
  }
}
