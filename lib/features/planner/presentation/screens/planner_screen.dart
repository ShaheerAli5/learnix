import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:learnix/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/widgets/app_bar_widget.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/state_widgets.dart';
import '../../../../core/widgets/shimmer_widgets.dart';
import '../../models/planner_model.dart';
import '../../providers/planner_provider.dart';

import '../../../../core/widgets/feedback_widgets.dart';

/// Study planner with calendar, tasks, pomodoro, and stats.
class PlannerScreen extends ConsumerStatefulWidget {
  const PlannerScreen({super.key});

  @override
  ConsumerState<PlannerScreen> createState() => _PlannerScreenState();
}

class _PlannerScreenState extends ConsumerState<PlannerScreen> {
  DateTime _selectedDate = DateTime.now();
  DateTime _focusedMonth = DateTime.now();

  int _pomodoroSeconds = 25 * 60;
  bool _isRunning = false;
  bool _isBreak = false;
  Timer? _pomodoroTimer;

  @override
  void dispose() {
    _pomodoroTimer?.cancel();
    super.dispose();
  }

  void _toggleTimer() {
    final l10n = AppLocalizations.of(context)!;
    if (_isRunning) {
      _pomodoroTimer?.cancel();
      setState(() => _isRunning = false);
      return;
    }
    setState(() => _isRunning = true);
    _pomodoroTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_pomodoroSeconds <= 0) {
        _pomodoroTimer?.cancel();
        setState(() {
          _isRunning = false;
          _isBreak = !_isBreak;
          _pomodoroSeconds = _isBreak ? 5 * 60 : 25 * 60;
        });
        if (mounted) {
          FeedbackManager.showSuccess(
            context,
            title: _isBreak ? 'Focus Session Done!' : 'Break Over!',
            message: _isBreak ? 'Time for a short break.' : 'Ready to focus again?',
          );
        }
        return;
      }
      if (mounted) setState(() => _pomodoroSeconds--);
    });
  }

  void _resetTimer() {
    _pomodoroTimer?.cancel();
    setState(() {
      _isRunning = false;
      _isBreak = false;
      _pomodoroSeconds = 25 * 60;
    });
  }

  void _toggleTask(String id) {
    ref.read(plannerProvider.notifier).toggleTask(id);
  }

  String _formatTime(int seconds) {
    final m = seconds ~/ 60;
    final s = seconds % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tasksAsync = ref.watch(plannerProvider);
    final statsAsync = ref.watch(plannerStatsProvider);

    return Scaffold(
      appBar: LearnixAppBar(title: l10n.planner),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppDimensions.spacingLg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.calendar,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
            const SizedBox(height: AppDimensions.spacingMd),
            _CalendarWidget(
              focusedMonth: _focusedMonth,
              selectedDate: _selectedDate,
              onMonthChanged: (d) => setState(() => _focusedMonth = d),
              onDateSelected: (d) => setState(() => _selectedDate = d),
            ),
            const SizedBox(height: AppDimensions.spacingXl),
            Text(
              l10n.todaysTasks,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
            const SizedBox(height: AppDimensions.spacingMd),
            tasksAsync.when(
              data: (tasks) {
                final today = DateTime(_selectedDate.year, _selectedDate.month, _selectedDate.day);
                final todayTasks = tasks.where((t) {
                  final due = DateTime(t.dueDate.year, t.dueDate.month, t.dueDate.day);
                  return due == today;
                }).toList();

                if (todayTasks.isEmpty) {
                  return EmptyState(
                    icon: Icons.task_outlined,
                    title: 'No Tasks',
                    message: 'No tasks planned for this day.',
                    actionLabel: 'Add Task',
                    onAction: () {},
                  );
                }

                return Column(
                  children: todayTasks.map(
                    (task) => Padding(
                      padding: const EdgeInsets.only(bottom: AppDimensions.spacingSm),
                      child: _TaskTile(
                        task: task,
                        onToggle: () => _toggleTask(task.id),
                      ),
                    ),
                  ).toList(),
                );
              },
              loading: () => const SkeletonLoader(itemCount: 2),
              error: (error, stack) => ErrorState(
                message: error.toString(),
                onRetry: () => ref.read(plannerProvider.notifier).fetchTasks(),
              ),
            ),
            const SizedBox(height: AppDimensions.spacingXl),
            Text(
              l10n.pomodoroTimer,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
            const SizedBox(height: AppDimensions.spacingMd),
            AppCard(
              child: Column(
                children: [
                  Text(
                    _isBreak ? l10n.breakTime : l10n.focusTime,
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                  ),
                  const SizedBox(height: AppDimensions.spacingMd),
                  Text(
                    _formatTime(_pomodoroSeconds),
                    style: Theme.of(context).textTheme.displayMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: _isBreak ? AppColors.success : AppColors.primary,
                        ),
                  ),
                  const SizedBox(height: AppDimensions.spacingLg),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      IconButton.filledTonal(
                        onPressed: _resetTimer,
                        icon: const Icon(Icons.restart_alt),
                        tooltip: l10n.resetTimer,
                      ),
                      const SizedBox(width: AppDimensions.spacingLg),
                      FilledButton.icon(
                        onPressed: _toggleTimer,
                        icon: Icon(_isRunning ? Icons.pause : Icons.play_arrow),
                        label: Text(_isRunning ? l10n.pauseTimer : l10n.startTimer),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppDimensions.spacingXl),
            Text(
              l10n.statistics,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
            const SizedBox(height: AppDimensions.spacingMd),
            statsAsync.when(
              data: (stats) => Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: _StatCard(
                          label: 'Study streak',
                          value: '${stats['streak'] ?? 0} days',
                          icon: Icons.local_fire_department,
                          color: AppColors.warning,
                        ),
                      ),
                      const SizedBox(width: AppDimensions.spacingMd),
                      Expanded(
                        child: _StatCard(
                          label: 'Hours this week',
                          value: '${stats['weeklyHours'] ?? 0}h',
                          icon: Icons.schedule,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppDimensions.spacingMd),
                  Row(
                    children: [
                      Expanded(
                        child: _StatCard(
                          label: 'Tasks done',
                          value: '${stats['completedTasks'] ?? 0}/${stats['totalTasks'] ?? 0}',
                          icon: Icons.task_alt,
                          color: AppColors.success,
                        ),
                      ),
                      const SizedBox(width: AppDimensions.spacingMd),
                      Expanded(
                        child: _StatCard(
                          label: 'Focus sessions',
                          value: '${stats['focusSessions'] ?? 0}',
                          icon: Icons.psychology_outlined,
                          color: AppColors.secondary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              loading: () => const SkeletonLoader(itemCount: 2),
              error: (error, stack) => ErrorState(
                message: error.toString(),
                onRetry: () => ref.refresh(plannerStatsProvider),
              ),
            ),
          ],
        ),
      ),
    );
  }
}


class _CalendarWidget extends StatelessWidget {
  const _CalendarWidget({
    required this.focusedMonth,
    required this.selectedDate,
    required this.onMonthChanged,
    required this.onDateSelected,
  });

  final DateTime focusedMonth;
  final DateTime selectedDate;
  final ValueChanged<DateTime> onMonthChanged;
  final ValueChanged<DateTime> onDateSelected;

  @override
  Widget build(BuildContext context) {
    final firstDay = DateTime(focusedMonth.year, focusedMonth.month, 1);
    final daysInMonth = DateTime(focusedMonth.year, focusedMonth.month + 1, 0).day;
    final startWeekday = firstDay.weekday % 7;

    return AppCard(
      padding: const EdgeInsets.all(AppDimensions.spacingMd),
      child: Column(
        children: [
          Row(
            children: [
              IconButton(
                icon: const Icon(Icons.chevron_left),
                onPressed: () => onMonthChanged(
                  DateTime(focusedMonth.year, focusedMonth.month - 1),
                ),
              ),
              Expanded(
                child: Text(
                  DateFormat.yMMMM().format(focusedMonth),
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                  textAlign: TextAlign.center,
                ),
              ),
              IconButton(
                icon: const Icon(Icons.chevron_right),
                onPressed: () => onMonthChanged(
                  DateTime(focusedMonth.year, focusedMonth.month + 1),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppDimensions.spacingSm),
          Row(
            children: ['S', 'M', 'T', 'W', 'T', 'F', 'S']
                .map(
                  (d) => Expanded(
                    child: Center(
                      child: Text(
                        d,
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: AppColors.textSecondary,
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: AppDimensions.spacingSm),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              childAspectRatio: 1.2,
            ),
            itemCount: startWeekday + daysInMonth,
            itemBuilder: (context, index) {
              if (index < startWeekday) return const SizedBox.shrink();
              final day = index - startWeekday + 1;
              final date = DateTime(focusedMonth.year, focusedMonth.month, day);
              final isSelected = date.year == selectedDate.year &&
                  date.month == selectedDate.month &&
                  date.day == selectedDate.day;
              final isToday = date.year == DateTime.now().year &&
                  date.month == DateTime.now().month &&
                  date.day == DateTime.now().day;

              return GestureDetector(
                onTap: () => onDateSelected(date),
                child: Container(
                  margin: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppColors.primary
                        : isToday
                            ? AppColors.primary.withValues(alpha: 0.12)
                            : null,
                    borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
                  ),
                  child: Center(
                    child: Text(
                      '$day',
                      style: TextStyle(
                        fontWeight: isSelected || isToday ? FontWeight.w700 : null,
                        color: isSelected ? Colors.white : null,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _TaskTile extends StatelessWidget {
  const _TaskTile({required this.task, required this.onToggle});

  final PlannerTaskModel task;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.spacingMd,
        vertical: AppDimensions.spacingSm,
      ),
      child: Row(
        children: [
          Checkbox(value: task.isCompleted, onChanged: (_) => onToggle()),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  task.title,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        decoration:
                            task.isCompleted ? TextDecoration.lineThrough : null,
                        color: task.isCompleted ? AppColors.textSecondary : null,
                      ),
                ),
                if (task.subject != null)
                  Text(
                    '${task.subject} · ${task.durationMinutes} min',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.textSecondary,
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

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: AppDimensions.iconMd),
          const SizedBox(height: AppDimensions.spacingSm),
          Text(
            value,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
          ),
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppColors.textSecondary,
                ),
          ),
        ],
      ),
    );
  }
}
