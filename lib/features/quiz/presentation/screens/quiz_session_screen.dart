import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:learnix/l10n/app_localizations.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/routes/route_names.dart';
import '../../../../core/widgets/app_bar_widget.dart';
import '../../models/quiz_model.dart';

const _mockQuestions = [
  QuizQuestionModel(
    id: 'q1',
    question: 'Which organelle is primarily responsible for photosynthesis?',
    options: ['Mitochondria', 'Chloroplast', 'Nucleus', 'Ribosome'],
    correctIndex: 1,
    explanation: 'Chloroplasts contain chlorophyll and carry out photosynthesis.',
  ),
  QuizQuestionModel(
    id: 'q2',
    question: 'What is the primary product of the light-dependent reactions?',
    options: ['Glucose', 'ATP and NADPH', 'CO₂', 'Oxygen only'],
    correctIndex: 1,
  ),
  QuizQuestionModel(
    id: 'q3',
    question: 'During which phase does carbon fixation occur?',
    options: ['Light reactions', 'Calvin cycle', 'Glycolysis', 'Krebs cycle'],
    correctIndex: 1,
  ),
  QuizQuestionModel(
    id: 'q4',
    question: 'Which pigment absorbs light most effectively in plants?',
    options: ['Carotene', 'Chlorophyll a', 'Xanthophyll', 'Anthocyanin'],
    correctIndex: 1,
  ),
  QuizQuestionModel(
    id: 'q5',
    question: 'What gas is released as a byproduct of photosynthesis?',
    options: ['Carbon dioxide', 'Nitrogen', 'Oxygen', 'Hydrogen'],
    correctIndex: 2,
  ),
];

/// Active quiz session with timer and multiple choice.
class QuizSessionScreen extends ConsumerStatefulWidget {
  const QuizSessionScreen({super.key});

  @override
  ConsumerState<QuizSessionScreen> createState() => _QuizSessionScreenState();
}

class _QuizSessionScreenState extends ConsumerState<QuizSessionScreen> {
  int _currentIndex = 0;
  int? _selectedIndex;
  int _score = 0;
  int _secondsRemaining = 30;
  Timer? _timer;

  QuizQuestionModel get _question => _mockQuestions[_currentIndex];
  double get _progress => (_currentIndex + 1) / _mockQuestions.length;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startTimer() {
    _timer?.cancel();
    _secondsRemaining = 30;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_secondsRemaining <= 0) {
        timer.cancel();
        _nextQuestion();
        return;
      }
      if (mounted) setState(() => _secondsRemaining--);
    });
  }

  void _selectOption(int index) {
    if (_selectedIndex != null) return;
    setState(() {
      _selectedIndex = index;
      if (index == _question.correctIndex) _score++;
    });
    Future<void>.delayed(const Duration(milliseconds: 900), () {
      if (mounted) _nextQuestion();
    });
  }

  void _nextQuestion() {
    if (_currentIndex >= _mockQuestions.length - 1) {
      _timer?.cancel();
      context.push(RouteNames.quizResult, extra: _score);
      return;
    }
    setState(() {
      _currentIndex++;
      _selectedIndex = null;
    });
    _startTimer();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: LearnixAppBar(
        title: l10n.quiz,
        showBack: true,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: AppDimensions.spacingMd),
            child: Center(
              child: _TimerBadge(seconds: _secondsRemaining),
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(AppDimensions.spacingLg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Text(
                  '${l10n.question} ${_currentIndex + 1} ${l10n.ofText} ${_mockQuestions.length}',
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                ),
                const Spacer(),
                Text(
                  l10n.timeRemaining,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                ),
              ],
            ),
            const SizedBox(height: AppDimensions.spacingSm),
            ClipRRect(
              borderRadius: BorderRadius.circular(AppDimensions.radiusFull),
              child: LinearProgressIndicator(
                value: _progress,
                minHeight: 6,
                backgroundColor: AppColors.divider,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: AppDimensions.spacingXxl),
            Text(
              _question.question,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                    height: 1.35,
                  ),
            ),
            const SizedBox(height: AppDimensions.spacingXl),
            Expanded(
              child: ListView.separated(
                itemCount: _question.options.length,
                separatorBuilder: (_, __) =>
                    const SizedBox(height: AppDimensions.spacingMd),
                itemBuilder: (context, index) {
                  return _OptionTile(
                    label: _question.options[index],
                    index: index,
                    selectedIndex: _selectedIndex,
                    correctIndex: _question.correctIndex,
                    onTap: () => _selectOption(index),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TimerBadge extends StatelessWidget {
  const _TimerBadge({required this.seconds});

  final int seconds;

  @override
  Widget build(BuildContext context) {
    final isLow = seconds <= 10;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.spacingMd,
        vertical: AppDimensions.spacingXs,
      ),
      decoration: BoxDecoration(
        color: (isLow ? AppColors.error : AppColors.primary).withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppDimensions.radiusFull),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.timer_outlined,
            size: 16,
            color: isLow ? AppColors.error : AppColors.primary,
          ),
          const SizedBox(width: 4),
          Text(
            '${seconds}s',
            style: TextStyle(
              fontWeight: FontWeight.w700,
              color: isLow ? AppColors.error : AppColors.primary,
            ),
          ),
        ],
      ),
    );
  }
}

class _OptionTile extends StatelessWidget {
  const _OptionTile({
    required this.label,
    required this.index,
    required this.selectedIndex,
    required this.correctIndex,
    required this.onTap,
  });

  final String label;
  final int index;
  final int? selectedIndex;
  final int correctIndex;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final letters = ['A', 'B', 'C', 'D'];
    Color? borderColor;
    Color? fillColor;

    if (selectedIndex != null) {
      if (index == correctIndex) {
        borderColor = AppColors.success;
        fillColor = AppColors.success.withValues(alpha: 0.1);
      } else if (index == selectedIndex) {
        borderColor = AppColors.error;
        fillColor = AppColors.error.withValues(alpha: 0.08);
      }
    }

    return Material(
      color: fillColor ?? Theme.of(context).cardColor,
      borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
      child: InkWell(
        onTap: selectedIndex == null ? onTap : null,
        borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
        child: Container(
          padding: const EdgeInsets.all(AppDimensions.spacingLg),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
            border: Border.all(
              color: borderColor ?? Theme.of(context).dividerColor,
              width: borderColor != null ? 2 : 1,
            ),
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: 16,
                backgroundColor: AppColors.primary.withValues(alpha: 0.12),
                child: Text(
                  letters[index],
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
              ),
              const SizedBox(width: AppDimensions.spacingMd),
              Expanded(
                child: Text(
                  label,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
              ),
              if (selectedIndex != null && index == correctIndex)
                const Icon(Icons.check_circle, color: AppColors.success),
              if (selectedIndex == index && index != correctIndex)
                const Icon(Icons.cancel, color: AppColors.error),
            ],
          ),
        ),
      ),
    );
  }
}
