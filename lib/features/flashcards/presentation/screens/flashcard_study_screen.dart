import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:learnix/l10n/app_localizations.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/utils/extensions.dart';
import '../../../../core/widgets/app_bar_widget.dart';
import '../../models/flashcard_model.dart';

const _mockCards = [
  FlashcardModel(
    id: '1',
    front: 'What is the powerhouse of the cell?',
    back: 'Mitochondria — generates ATP through cellular respiration.',
  ),
  FlashcardModel(
    id: '2',
    front: 'Define photosynthesis.',
    back: 'The process by which plants convert light energy into chemical energy (glucose).',
  ),
  FlashcardModel(
    id: '3',
    front: 'What is DNA?',
    back: 'Deoxyribonucleic acid — the molecule that carries genetic instructions.',
  ),
  FlashcardModel(
    id: '4',
    front: 'Name the four bases of DNA.',
    back: 'Adenine (A), Thymine (T), Guanine (G), and Cytosine (C).',
  ),
  FlashcardModel(
    id: '5',
    front: 'What is osmosis?',
    back: 'The movement of water across a semipermeable membrane from low to high solute concentration.',
  ),
];

/// Flashcard study session with flip and swipe gestures.
class FlashcardStudyScreen extends ConsumerStatefulWidget {
  const FlashcardStudyScreen({super.key});

  @override
  ConsumerState<FlashcardStudyScreen> createState() =>
      _FlashcardStudyScreenState();
}

class _FlashcardStudyScreenState extends ConsumerState<FlashcardStudyScreen>
    with SingleTickerProviderStateMixin {
  int _currentIndex = 0;
  bool _showBack = false;
  late AnimationController _flipController;
  late Animation<double> _flipAnimation;
  Offset _dragOffset = Offset.zero;

  FlashcardModel get _card => _mockCards[_currentIndex];

  @override
  void initState() {
    super.initState();
    _flipController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _flipAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _flipController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _flipController.dispose();
    super.dispose();
  }

  void _flip() {
    if (_flipController.isAnimating) return;
    if (_showBack) {
      _flipController.reverse();
    } else {
      _flipController.forward();
    }
    setState(() => _showBack = !_showBack);
  }

  void _nextCard({bool known = true}) {
    if (_currentIndex >= _mockCards.length - 1) {
      context.showSnack(AppLocalizations.of(context)!.finish);
      return;
    }
    setState(() {
      _currentIndex++;
      _showBack = false;
      _dragOffset = Offset.zero;
    });
    _flipController.reset();
  }

  void _onDragUpdate(DragUpdateDetails details) {
    setState(() => _dragOffset += details.delta);
  }

  void _onDragEnd(DragEndDetails details) {
    if (_dragOffset.dx.abs() > 100) {
      _nextCard(known: _dragOffset.dx > 0);
    } else {
      setState(() => _dragOffset = Offset.zero);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: LearnixAppBar(
        title: l10n.studyMode,
        showBack: true,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: AppDimensions.spacingMd),
            child: Center(
              child: Text(
                '${_currentIndex + 1} / ${_mockCards.length}',
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: AppColors.textSecondary,
                    ),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimensions.spacingLg,
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(AppDimensions.radiusFull),
              child: LinearProgressIndicator(
                value: (_currentIndex + 1) / _mockCards.length,
                minHeight: 4,
                backgroundColor: AppColors.divider,
                color: AppColors.secondary,
              ),
            ),
          ),
          Expanded(
            child: Center(
              child: GestureDetector(
                onTap: _flip,
                onPanUpdate: _onDragUpdate,
                onPanEnd: _onDragEnd,
                child: Transform.translate(
                  offset: _dragOffset,
                  child: Transform.rotate(
                    angle: _dragOffset.dx * 0.001,
                    child: AnimatedBuilder(
                      animation: _flipAnimation,
                      builder: (context, child) {
                        final angle = _flipAnimation.value * 3.14159;
                        final showBack = angle > 1.5708;

                        return Transform(
                          alignment: Alignment.center,
                          transform: Matrix4.identity()
                            ..setEntry(3, 2, 0.001)
                            ..rotateY(angle),
                          child: showBack
                              ? Transform(
                                  alignment: Alignment.center,
                                  transform: Matrix4.identity()..rotateY(3.14159),
                                  child: _CardFace(
                                    text: _card.back,
                                    label: l10n.learning,
                                    color: AppColors.secondary,
                                    isBack: true,
                                  ),
                                )
                              : _CardFace(
                                  text: _card.front,
                                  label: l10n.question,
                                  color: AppColors.primary,
                                ),
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppDimensions.spacingLg,
              0,
              AppDimensions.spacingLg,
              AppDimensions.spacingXl,
            ),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _nextCard(known: false),
                    icon: const Icon(Icons.close, color: AppColors.error),
                    label: Text(l10n.learning),
                  ),
                ),
                const SizedBox(width: AppDimensions.spacingMd),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: _flip,
                    icon: const Icon(Icons.flip),
                    label: Text(l10n.flip),
                  ),
                ),
                const SizedBox(width: AppDimensions.spacingMd),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _nextCard(known: true),
                    icon: const Icon(Icons.check, color: AppColors.success),
                    label: Text(l10n.known),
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

class _CardFace extends StatelessWidget {
  const _CardFace({
    required this.text,
    required this.label,
    required this.color,
    this.isBack = false,
  });

  final String text;
  final String label;
  final Color color;
  final bool isBack;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: MediaQuery.sizeOf(context).width * 0.85,
      height: MediaQuery.sizeOf(context).height * 0.45,
      padding: const EdgeInsets.all(AppDimensions.spacingXl),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            color.withValues(alpha: 0.15),
            color.withValues(alpha: 0.05),
          ],
        ),
        borderRadius: BorderRadius.circular(AppDimensions.radiusXl),
        border: Border.all(color: color.withValues(alpha: 0.3), width: 2),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.15),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimensions.spacingMd,
              vertical: AppDimensions.spacingXs,
            ),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(AppDimensions.radiusFull),
            ),
            child: Text(
              label,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.w600,
                fontSize: 12,
              ),
            ),
          ),
          const Spacer(),
          Text(
            text,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                  height: 1.4,
                ),
            textAlign: TextAlign.center,
          ),
          const Spacer(),
          if (!isBack)
            Center(
              child: Text(
                AppLocalizations.of(context)!.flip,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.textSecondary,
                    ),
              ),
            ),
        ],
      ),
    );
  }
}
