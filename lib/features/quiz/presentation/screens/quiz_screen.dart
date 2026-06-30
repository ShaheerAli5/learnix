import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:learnix/l10n/app_localizations.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/routes/route_names.dart';
import '../../../../core/utils/responsive_utils.dart';
import '../../../../core/widgets/app_bar_widget.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../models/quiz_model.dart';

const _mockCategories = [
  QuizCategoryModel(
    id: 'biology',
    name: 'Biology',
    icon: 'science',
    questionCount: 20,
    difficulty: 'easy',
  ),
  QuizCategoryModel(
    id: 'chemistry',
    name: 'Chemistry',
    icon: 'biotech',
    questionCount: 15,
    difficulty: 'medium',
  ),
  QuizCategoryModel(
    id: 'physics',
    name: 'Physics',
    icon: 'bolt',
    questionCount: 18,
    difficulty: 'hard',
  ),
  QuizCategoryModel(
    id: 'math',
    name: 'Mathematics',
    icon: 'calculate',
    questionCount: 25,
    difficulty: 'medium',
  ),
  QuizCategoryModel(
    id: 'history',
    name: 'History',
    icon: 'history_edu',
    questionCount: 12,
    difficulty: 'easy',
  ),
  QuizCategoryModel(
    id: 'cs',
    name: 'Computer Science',
    icon: 'computer',
    questionCount: 22,
    difficulty: 'hard',
  ),
];

enum QuizDifficulty { all, easy, medium, hard }

/// Quiz hub with category grid and difficulty filter.
class QuizScreen extends ConsumerStatefulWidget {
  const QuizScreen({super.key});

  @override
  ConsumerState<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends ConsumerState<QuizScreen> {
  QuizDifficulty _difficulty = QuizDifficulty.all;
  String? _selectedCategoryId;

  List<QuizCategoryModel> get _filtered {
    if (_difficulty == QuizDifficulty.all) return _mockCategories;
    final key = _difficulty.name;
    return _mockCategories.where((c) => c.difficulty == key).toList();
  }

  IconData _iconFor(String icon) => switch (icon) {
        'science' => Icons.science_outlined,
        'biotech' => Icons.biotech_outlined,
        'bolt' => Icons.bolt_outlined,
        'calculate' => Icons.calculate_outlined,
        'history_edu' => Icons.history_edu_outlined,
        'computer' => Icons.computer_outlined,
        _ => Icons.quiz_outlined,
      };

  Color _colorFor(int index) =>
      AppColors.noteLabelColors[index % AppColors.noteLabelColors.length];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final categories = _filtered;

    return Scaffold(
      appBar: LearnixAppBar(title: l10n.quiz, showBack: true),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: ResponsiveUtils.pagePadding(context).copyWith(
              top: AppDimensions.spacingLg,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.difficulty,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
                const SizedBox(height: AppDimensions.spacingSm),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _DifficultyChip(
                        label: l10n.filterAll,
                        selected: _difficulty == QuizDifficulty.all,
                        onTap: () => setState(() => _difficulty = QuizDifficulty.all),
                      ),
                      _DifficultyChip(
                        label: l10n.easy,
                        selected: _difficulty == QuizDifficulty.easy,
                        color: AppColors.success,
                        onTap: () => setState(() => _difficulty = QuizDifficulty.easy),
                      ),
                      _DifficultyChip(
                        label: l10n.medium,
                        selected: _difficulty == QuizDifficulty.medium,
                        color: AppColors.warning,
                        onTap: () => setState(() => _difficulty = QuizDifficulty.medium),
                      ),
                      _DifficultyChip(
                        label: l10n.hard,
                        selected: _difficulty == QuizDifficulty.hard,
                        color: AppColors.error,
                        onTap: () => setState(() => _difficulty = QuizDifficulty.hard),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppDimensions.spacingLg),
                Text(
                  l10n.categories,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ],
            ),
          ),
          Expanded(
            child: categories.isEmpty
                ? Center(
                    child: Text(
                      l10n.noResults,
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            color: AppColors.textSecondary,
                          ),
                    ),
                  )
                : GridView.builder(
                    padding: ResponsiveUtils.pagePadding(context).copyWith(
                      bottom: AppDimensions.spacingXxl,
                    ),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: ResponsiveUtils.gridCrossAxisCount(context),
                      mainAxisSpacing: AppDimensions.spacingMd,
                      crossAxisSpacing: AppDimensions.spacingMd,
                      childAspectRatio: 0.95,
                    ),
                    itemCount: categories.length,
                    itemBuilder: (context, index) {
                      final category = categories[index];
                      final isSelected = _selectedCategoryId == category.id;
                      return _CategoryCard(
                        category: category,
                        icon: _iconFor(category.icon),
                        color: _colorFor(index),
                        isSelected: isSelected,
                        onTap: () => setState(
                          () => _selectedCategoryId = category.id,
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppDimensions.spacingLg),
          child: PrimaryButton(
            label: l10n.startQuiz,
            icon: Icons.play_arrow,
            onPressed: _selectedCategoryId == null
                ? null
                : () => context.push(RouteNames.quizSession),
          ),
        ),
      ),
    );
  }
}

class _DifficultyChip extends StatelessWidget {
  const _DifficultyChip({
    required this.label,
    required this.selected,
    required this.onTap,
    this.color,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final activeColor = color ?? AppColors.primary;

    return Padding(
      padding: const EdgeInsets.only(right: AppDimensions.spacingSm),
      child: FilterChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => onTap(),
        selectedColor: activeColor.withValues(alpha: 0.15),
        checkmarkColor: activeColor,
        labelStyle: TextStyle(
          color: selected ? activeColor : AppColors.textSecondary,
          fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
        ),
      ),
    );
  }
}

class _CategoryCard extends StatelessWidget {
  const _CategoryCard({
    required this.category,
    required this.icon,
    required this.color,
    required this.isSelected,
    required this.onTap,
  });

  final QuizCategoryModel category;
  final IconData icon;
  final Color color;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Theme.of(context).cardColor,
      borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
      elevation: isSelected ? 2 : 0,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
            border: Border.all(
              color: isSelected ? color : Theme.of(context).dividerColor,
              width: isSelected ? 2 : 1,
            ),
          ),
          padding: const EdgeInsets.all(AppDimensions.spacingLg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(AppDimensions.spacingSm),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
                ),
                child: Icon(icon, color: color),
              ),
              const Spacer(),
              Text(
                category.name,
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
              ),
              const SizedBox(height: AppDimensions.spacingXs),
              Text(
                '${category.questionCount} questions',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.textSecondary,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
