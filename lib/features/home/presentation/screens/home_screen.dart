import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/routes/route_names.dart';
import '../../../../core/utils/extensions.dart';
import '../../../../core/utils/responsive_utils.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_search_bar.dart';
import '../../../../core/widgets/profile_avatar.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../authentication/providers/auth_provider.dart';
import '../../../chat/models/chat_model.dart';
import '../../../chat/repositories/chat_repository.dart';
import '../../../notes/models/note_model.dart';
import '../../../notes/repositories/notes_repository.dart';
import '../../repositories/dashboard_repository.dart';
import '../../../../core/widgets/shimmer_widgets.dart';
import '../../../../core/widgets/state_widgets.dart';


/// Dashboard home screen with study overview and quick actions.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final auth = ref.watch(authProvider);
    final userName = auth.user?.fullName ?? l10n.appName;
    final chatsAsync = ref.watch(chatsProvider);
    final notesAsync = ref.watch(notesProvider);
    final dashboardAsync = ref.watch(dashboardDataProvider);

    return Scaffold(
      body: Stack(
        children: [
          // Background Gradient Blob
          Positioned(
            top: -100,
            right: -100,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    AppColors.primary.withValues(alpha: 0.08),
                    AppColors.primary.withValues(alpha: 0.0),
                  ],
                ),
              ),
            ),
          ),
          SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: ResponsiveUtils.contentWidth(context),
                ),
                child: CustomScrollView(
                  physics: const BouncingScrollPhysics(),
                  slivers: [
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: ResponsiveUtils.pagePadding(context).copyWith(
                          top: AppDimensions.spacingLg,
                          bottom: AppDimensions.spacingMd,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _HomeHeader(userName: userName),
                            const SizedBox(height: AppDimensions.spacingXl),
                            AppSearchBar(hint: l10n.searchHint),
                            const SizedBox(height: AppDimensions.spacingXl),
                            dashboardAsync.when(
                              data: (data) => _TodaysGoalCard(
                                l10n: l10n,
                                goalMinutes: data['dailyGoal'] ?? 60,
                                completedMinutes: data['completedMinutes'] ?? 0,
                              ),
                              loading: () => ShimmerBox(height: 160),
                              error: (_, __) => const SizedBox.shrink(),
                            ),
                            const SizedBox(height: AppDimensions.spacingXl),
                            _SectionHeader(title: l10n.studyProgress),
                            const SizedBox(height: AppDimensions.spacingMd),
                            dashboardAsync.when(
                              data: (data) => _StudyProgressSection(
                                subjects: (data['subjects'] as List? ?? []),
                              ),
                              loading: () => const _RecentListShimmer(),
                              error: (_, __) => const SizedBox.shrink(),
                            ),
                            const SizedBox(height: AppDimensions.spacingXl),
                            _SectionHeader(title: l10n.continueLearning),
                            const SizedBox(height: AppDimensions.spacingMd),
                            dashboardAsync.when(
                              data: (data) => _ContinueLearningSection(
                                courses: (data['activeCourses'] as List? ?? []),
                              ),
                              loading: () => ShimmerBox(height: 170),
                              error: (_, __) => const SizedBox.shrink(),
                            ),


                            const SizedBox(height: AppDimensions.spacingXl),
                            _SectionHeader(title: l10n.quickActions),
                            const SizedBox(height: AppDimensions.spacingMd),
                            _QuickActionsGrid(l10n: l10n),
                            const SizedBox(height: AppDimensions.spacingXl),
                            _SectionHeader(title: l10n.recentChats),
                            const SizedBox(height: AppDimensions.spacingMd),
                            _RecentChatsSection(chatsAsync: chatsAsync, l10n: l10n),
                            const SizedBox(height: AppDimensions.spacingXl),
                            _SectionHeader(title: l10n.recentNotes),
                            const SizedBox(height: AppDimensions.spacingMd),
                            _RecentNotesSection(notesAsync: notesAsync, l10n: l10n),
                            const SizedBox(height: AppDimensions.spacing3xl),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}


class _HomeHeader extends ConsumerWidget {
  const _HomeHeader({required this.userName});

  final String userName;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final auth = ref.watch(authProvider);
    final greeting = _localizedGreeting(l10n);

    return Row(
      children: [
        ProfileAvatar(
          name: auth.user?.fullName,
          imageUrl: auth.user?.avatarUrl,
          size: AppDimensions.avatarMd,
          onTap: () => context.go(RouteNames.profile),
        ),
        const SizedBox(width: AppDimensions.spacingMd),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                greeting,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.textSecondary,
                      fontWeight: FontWeight.w500,
                    ),
              ),
              const SizedBox(height: 2),
              Text(
                userName,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.5,
                    ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
        Stack(
          children: [
            IconButton(
              onPressed: () => context.push(RouteNames.notifications),
              icon: const Icon(Icons.notifications_none_rounded, size: 28),
              tooltip: l10n.notifications,
              color: AppColors.textPrimary,
            ),
            Positioned(
              right: 12,
              top: 12,
              child: Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: AppColors.error,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  String _localizedGreeting(AppLocalizations l10n) {
    return switch (GreetingUtils.greetingKey()) {
      'goodMorning' => l10n.goodMorning,
      'goodAfternoon' => l10n.goodAfternoon,
      'goodEvening' => l10n.goodEvening,
      _ => l10n.goodMorning,
    };
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
                letterSpacing: -0.2,
              ),
        ),
        TextButton(
          onPressed: () {},
          child: const Text('See All'),
        ),
      ],
    );
  }
}

class _TodaysGoalCard extends StatelessWidget {
  const _TodaysGoalCard({
    required this.l10n,
    required this.goalMinutes,
    required this.completedMinutes,
  });

  final AppLocalizations l10n;
  final int goalMinutes;
  final int completedMinutes;

  @override
  Widget build(BuildContext context) {
    final progress = goalMinutes > 0 ? (completedMinutes / goalMinutes).clamp(0.0, 1.0) : 0.0;
    final isDark = Theme.of(context).brightness == Brightness.dark;


    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppDimensions.spacingXl),
      decoration: BoxDecoration(
        gradient: AppColors.primaryGradient,
        borderRadius: BorderRadius.circular(AppDimensions.radiusXl),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(AppDimensions.spacingMd),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
                ),
                child: const Icon(
                  Icons.auto_awesome_rounded,
                  color: Colors.white,
                  size: AppDimensions.iconMd,
                ),
              ),
              const SizedBox(width: AppDimensions.spacingMd),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.todaysGoal,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                    ),
                    Text(
                      'You\'re doing great!',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Colors.white.withValues(alpha: 0.8),
                          ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDimensions.spacingMd,
                  vertical: AppDimensions.spacingXs,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(AppDimensions.radiusFull),
                ),
                child: Text(
                  '${(progress * 100).round()}%',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 14,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppDimensions.spacingXl),
          Stack(
            children: [
              Container(
                height: 12,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(AppDimensions.radiusFull),
                ),
              ),
              LayoutBuilder(
                builder: (context, constraints) {
                  return Container(
                    height: 12,
                    width: constraints.maxWidth * progress,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(AppDimensions.radiusFull),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.white.withValues(alpha: 0.5),
                          blurRadius: 8,
                        ),
                      ],
                    ),
                  );
                },
              ),
            ],
          ),
          const SizedBox(height: AppDimensions.spacingMd),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '$completedMinutes mins completed',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Colors.white.withValues(alpha: 0.9),
                      fontWeight: FontWeight.w600,
                    ),
              ),
              Text(
                'Goal: $goalMinutes mins',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Colors.white.withValues(alpha: 0.7),
                    ),
              ),
            ],
          ),

        ],
      ),
    );
  }
}

class _StudyProgressSection extends StatelessWidget {
  const _StudyProgressSection({required this.subjects});

  final List<dynamic> subjects;

  @override
  Widget build(BuildContext context) {
    if (subjects.isEmpty) {
      return const _RecentEmptyCard(
        icon: Icons.bar_chart,
        title: 'No Progress Yet',
        subtitle: 'Start studying to see your progress.',
      );
    }

    return Column(
      children: subjects
          .map(
            (subject) {
              final name = subject['name'] as String? ?? 'Subject';
              final progress = (subject['progress'] as num? ?? 0).toDouble();
              final color = AppColors.noteLabelColors[subjects.indexOf(subject) % AppColors.noteLabelColors.length];
              
              return Padding(
                padding: const EdgeInsets.only(bottom: AppDimensions.spacingMd),
                child: AppCard(
                  padding: const EdgeInsets.all(AppDimensions.spacingLg),
                  child: Row(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: color.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
                        ),
                        child: Icon(Icons.menu_book_rounded, color: color, size: 24),
                      ),
                      const SizedBox(width: AppDimensions.spacingMd),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  name,
                                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                        fontWeight: FontWeight.w700,
                                      ),
                                ),
                                Text(
                                  '${(progress * 100).round()}%',
                                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                        color: color,
                                        fontWeight: FontWeight.w800,
                                      ),
                                ),
                              ],
                            ),
                            const SizedBox(height: AppDimensions.spacingSm),
                            Stack(
                              children: [
                                Container(
                                  height: 6,
                                  width: double.infinity,
                                  decoration: BoxDecoration(
                                    color: AppColors.divider,
                                    borderRadius: BorderRadius.circular(AppDimensions.radiusFull),
                                  ),
                                ),
                                LayoutBuilder(
                                  builder: (context, constraints) {
                                    return Container(
                                      height: 6,
                                      width: constraints.maxWidth * progress,
                                      decoration: BoxDecoration(
                                        color: color,
                                        borderRadius: BorderRadius.circular(AppDimensions.radiusFull),
                                      ),
                                    );
                                  },
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          )
          .toList(),
    );
  }
}

class _ContinueLearningSection extends StatelessWidget {
  const _ContinueLearningSection({required this.courses});

  final List<dynamic> courses;

  @override
  Widget build(BuildContext context) {
    if (courses.isEmpty) {
      return const _RecentEmptyCard(
        icon: Icons.school_outlined,
        title: 'No Active Courses',
        subtitle: 'Enroll in a course to continue learning.',
      );
    }

    final cardWidth = ResponsiveUtils.isTablet(context) ? 240.0 : 200.0;

    return SizedBox(
      height: 170,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        itemCount: courses.length,
        padding: const EdgeInsets.symmetric(vertical: 4),
        separatorBuilder: (_, __) => const SizedBox(width: AppDimensions.spacingMd),
        itemBuilder: (context, index) {
          final course = courses[index];
          final title = course['title'] as String? ?? 'Course';
          final subtitle = course['subtitle'] as String? ?? '';
          final progress = (course['progress'] as num? ?? 0).toDouble();
          final color = AppColors.noteLabelColors[index % AppColors.noteLabelColors.length];

          return SizedBox(
            width: cardWidth,
            child: AppCard(
              onTap: () => context.push(RouteNames.quiz),
              padding: const EdgeInsets.all(AppDimensions.spacingLg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(AppDimensions.spacingSm),
                        decoration: BoxDecoration(
                          color: color.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
                        ),
                        child: Icon(Icons.school_outlined, color: color, size: 22),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: color.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(AppDimensions.radiusFull),
                        ),
                        child: Text(
                          '${(progress * 100).round()}%',
                          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                color: color,
                                fontWeight: FontWeight.w800,
                              ),
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  Text(
                    title,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.2,
                        ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.textSecondary,
                          fontWeight: FontWeight.w500,
                        ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: AppDimensions.spacingMd),
                  Stack(
                    children: [
                      Container(
                        height: 4,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: AppColors.divider,
                          borderRadius: BorderRadius.circular(AppDimensions.radiusFull),
                        ),
                      ),
                      FractionallySizedBox(
                        widthFactor: progress,
                        child: Container(
                          height: 4,
                          decoration: BoxDecoration(
                            color: color,
                            borderRadius: BorderRadius.circular(AppDimensions.radiusFull),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}


class _QuickActionsGrid extends StatelessWidget {
  const _QuickActionsGrid({required this.l10n});

  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final crossAxisCount = ResponsiveUtils.gridCrossAxisCount(context, phone: 3);

    final actions = [
      _QuickAction(
        label: l10n.aiChat,
        icon: Icons.smart_toy_outlined,
        color: AppColors.primary,
        route: RouteNames.chat,
      ),
      _QuickAction(
        label: l10n.scanNotes,
        icon: Icons.document_scanner_outlined,
        color: AppColors.secondary,
        route: RouteNames.scanner,
      ),
      _QuickAction(
        label: l10n.quiz,
        icon: Icons.quiz_outlined,
        color: AppColors.warning,
        route: RouteNames.quiz,
      ),
      _QuickAction(
        label: l10n.flashcards,
        icon: Icons.style_outlined,
        color: AppColors.accent,
        route: RouteNames.flashcards,
      ),
      _QuickAction(
        label: l10n.homeworkHelper,
        icon: Icons.school_outlined,
        color: AppColors.error,
        route: RouteNames.chat,
      ),
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        mainAxisSpacing: AppDimensions.spacingMd,
        crossAxisSpacing: AppDimensions.spacingMd,
        childAspectRatio: 0.95,
      ),
      itemCount: actions.length,
      itemBuilder: (context, index) {
        final action = actions[index];
        return AppCard(
          onTap: () => context.push(action.route),
          padding: const EdgeInsets.all(AppDimensions.spacingMd),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(AppDimensions.spacingMd),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      action.color.withValues(alpha: 0.2),
                      action.color.withValues(alpha: 0.05),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
                ),
                child: Icon(
                  action.icon,
                  color: action.color,
                  size: 28,
                ),
              ),
              const SizedBox(height: AppDimensions.spacingMd),
              Text(
                action.label,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.1,
                    ),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        );
      },
    );
  }
}

class _QuickAction {
  const _QuickAction({
    required this.label,
    required this.icon,
    required this.color,
    required this.route,
  });

  final String label;
  final IconData icon;
  final Color color;
  final String route;
}

class _RecentChatsSection extends StatelessWidget {
  const _RecentChatsSection({
    required this.chatsAsync,
    required this.l10n,
  });

  final AsyncValue<List<ChatModel>> chatsAsync;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    return chatsAsync.when(
      loading: () => const _RecentListShimmer(),
      error: (_, __) => _RecentErrorCard(message: l10n.somethingWentWrong),
      data: (chats) {
        if (chats.isEmpty) {
          return _RecentEmptyCard(
            icon: Icons.chat_bubble_outline,
            title: l10n.emptyStateTitle,
            subtitle: l10n.emptyStateSubtitle,
          );
        }

        final recent = chats.take(3).toList();
        return Column(
          children: recent
              .map(
                (chat) => Padding(
                  padding: const EdgeInsets.only(bottom: AppDimensions.spacingSm),
                  child: AppCard(
                    onTap: () => context.push('${RouteNames.chat}/${chat.id}'),
                    padding: const EdgeInsets.all(AppDimensions.spacingLg),
                    child: Row(
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: AppColors.primary.withValues(alpha: 0.1),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.chat_bubble_rounded,
                            color: AppColors.primary,
                            size: 22,
                          ),
                        ),
                        const SizedBox(width: AppDimensions.spacingMd),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                chat.title,
                                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                      fontWeight: FontWeight.w700,
                                    ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              if (chat.preview != null) ...[
                                const SizedBox(height: 2),
                                Text(
                                  chat.preview!,
                                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                        color: AppColors.textSecondary,
                                        fontWeight: FontWeight.w500,
                                      ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(width: AppDimensions.spacingSm),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              _formatRelativeTime(chat.updatedAt),
                              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                    color: AppColors.textSecondary,
                                    fontWeight: FontWeight.w600,
                                  ),
                            ),
                            const SizedBox(height: 4),
                            const Icon(
                              Icons.arrow_forward_ios_rounded,
                              size: 12,
                              color: AppColors.textSecondary,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              )
              .toList(),
        );
      },
    );
  }
}

class _RecentNotesSection extends StatelessWidget {
  const _RecentNotesSection({
    required this.notesAsync,
    required this.l10n,
  });

  final AsyncValue<List<NoteModel>> notesAsync;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    return notesAsync.when(
      loading: () => const _RecentListShimmer(),
      error: (_, __) => _RecentErrorCard(message: l10n.somethingWentWrong),
      data: (notes) {
        if (notes.isEmpty) {
          return _RecentEmptyCard(
            icon: Icons.note_alt_outlined,
            title: l10n.emptyStateTitle,
            subtitle: l10n.emptyStateSubtitle,
          );
        }

        final recent = notes.take(3).toList();
        return Column(
          children: recent
              .map(
                (note) => Padding(
                  padding: const EdgeInsets.only(bottom: AppDimensions.spacingSm),
                  child: AppCard(
                    onTap: () => context.push(
                      '${RouteNames.noteEditor}?id=${note.id}',
                    ),
                    padding: const EdgeInsets.all(AppDimensions.spacingLg),
                    child: Row(
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: (note.labelColor ?? AppColors.primary).withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
                          ),
                          child: Icon(
                            Icons.note_alt_rounded,
                            color: note.labelColor ?? AppColors.primary,
                            size: 22,
                          ),
                        ),
                        const SizedBox(width: AppDimensions.spacingMd),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                note.title,
                                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                      fontWeight: FontWeight.w700,
                                    ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                note.content,
                                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: AppColors.textSecondary,
                                      fontWeight: FontWeight.w500,
                                    ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: AppDimensions.spacingSm),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              _formatRelativeTime(note.updatedAt),
                              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                    color: AppColors.textSecondary,
                                    fontWeight: FontWeight.w600,
                                  ),
                            ),
                            const SizedBox(height: 4),
                            const Icon(
                              Icons.arrow_forward_ios_rounded,
                              size: 12,
                              color: AppColors.textSecondary,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              )
              .toList(),
        );
      },
    );
  }
}

class _RecentListShimmer extends StatelessWidget {
  const _RecentListShimmer();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: List.generate(
        2,
        (_) => Padding(
          padding: const EdgeInsets.only(bottom: AppDimensions.spacingSm),
          child: AppCard(
            padding: const EdgeInsets.all(AppDimensions.spacingLg),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppColors.divider,
                    borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
                  ),
                ),
                const SizedBox(width: AppDimensions.spacingMd),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        height: 14,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: AppColors.divider,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      const SizedBox(height: AppDimensions.spacingSm),
                      Container(
                        height: 12,
                        width: 120,
                        decoration: BoxDecoration(
                          color: AppColors.divider,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RecentEmptyCard extends StatelessWidget {
  const _RecentEmptyCard({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Row(
        children: [
          Icon(icon, color: AppColors.textSecondary),
          const SizedBox(width: AppDimensions.spacingMd),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: Theme.of(context).textTheme.bodyLarge),
                Text(
                  subtitle,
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

class _RecentErrorCard extends StatelessWidget {
  const _RecentErrorCard({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Row(
        children: [
          const Icon(Icons.error_outline, color: AppColors.error),
          const SizedBox(width: AppDimensions.spacingMd),
          Expanded(child: Text(message)),
        ],
      ),
    );
  }
}

String _formatRelativeTime(DateTime dateTime) {
  final diff = DateTime.now().difference(dateTime);
  if (diff.inMinutes < 1) return 'now';
  if (diff.inMinutes < 60) return '${diff.inMinutes}m';
  if (diff.inHours < 24) return '${diff.inHours}h';
  if (diff.inDays < 7) return '${diff.inDays}d';
  return '${dateTime.day}/${dateTime.month}';
}
