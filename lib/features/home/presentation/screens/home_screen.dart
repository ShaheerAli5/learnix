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

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: ResponsiveUtils.contentWidth(context),
            ),
            child: CustomScrollView(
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
                        const SizedBox(height: AppDimensions.spacingLg),
                        AppSearchBar(hint: l10n.searchHint),
                        const SizedBox(height: AppDimensions.spacingXl),
                        _TodaysGoalCard(l10n: l10n),
                        const SizedBox(height: AppDimensions.spacingXl),
                        _SectionTitle(title: l10n.studyProgress),
                        const SizedBox(height: AppDimensions.spacingMd),
                        const _StudyProgressSection(),
                        const SizedBox(height: AppDimensions.spacingXl),
                        _SectionTitle(title: l10n.continueLearning),
                        const SizedBox(height: AppDimensions.spacingMd),
                        const _ContinueLearningSection(),
                        const SizedBox(height: AppDimensions.spacingXl),
                        _SectionTitle(title: l10n.quickActions),
                        const SizedBox(height: AppDimensions.spacingMd),
                        _QuickActionsGrid(l10n: l10n),
                        const SizedBox(height: AppDimensions.spacingXl),
                        _SectionTitle(title: l10n.recentChats),
                        const SizedBox(height: AppDimensions.spacingMd),
                        _RecentChatsSection(chatsAsync: chatsAsync, l10n: l10n),
                        const SizedBox(height: AppDimensions.spacingXl),
                        _SectionTitle(title: l10n.recentNotes),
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
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                greeting,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.textSecondary,
                    ),
              ),
              const SizedBox(height: AppDimensions.spacingXs),
              Text(
                userName,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
        IconButton(
          onPressed: () => context.push(RouteNames.notifications),
          icon: const Icon(Icons.notifications_outlined),
          tooltip: l10n.notifications,
        ),
        ProfileAvatar(
          name: auth.user?.fullName,
          imageUrl: auth.user?.avatarUrl,
          size: AppDimensions.avatarMd,
          onTap: () => context.go(RouteNames.profile),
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

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
          ),
    );
  }
}

class _TodaysGoalCard extends StatelessWidget {
  const _TodaysGoalCard({required this.l10n});

  final AppLocalizations l10n;

  static const _goalMinutes = 45;
  static const _completedMinutes = 30;

  @override
  Widget build(BuildContext context) {
    final progress = _completedMinutes / _goalMinutes;

    return AppCard(
      padding: const EdgeInsets.all(AppDimensions.spacingXl),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.primary.withValues(alpha: 0.06),
          borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
        ),
        padding: const EdgeInsets.all(AppDimensions.spacingLg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(AppDimensions.spacingSm),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
                  ),
                  child: const Icon(
                    Icons.flag_rounded,
                    color: AppColors.primary,
                    size: AppDimensions.iconMd,
                  ),
                ),
                const SizedBox(width: AppDimensions.spacingMd),
                Expanded(
                  child: Text(
                    l10n.todaysGoal,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                ),
                Text(
                  '${(progress * 100).round()}%',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w700,
                      ),
                ),
              ],
            ),
            const SizedBox(height: AppDimensions.spacingLg),
            ClipRRect(
              borderRadius: BorderRadius.circular(AppDimensions.radiusFull),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 8,
                backgroundColor: AppColors.divider,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: AppDimensions.spacingSm),
            Text(
              '$_completedMinutes / $_goalMinutes min',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.textSecondary,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StudyProgressSection extends StatelessWidget {
  const _StudyProgressSection();

  static const _subjects = [
    _StudySubject('Mathematics', 0.72, AppColors.primary),
    _StudySubject('Physics', 0.45, AppColors.secondary),
    _StudySubject('Biology', 0.88, AppColors.accent),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      children: _subjects
          .map(
            (subject) => Padding(
              padding: const EdgeInsets.only(bottom: AppDimensions.spacingMd),
              child: AppCard(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDimensions.spacingLg,
                  vertical: AppDimensions.spacingMd,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          subject.name,
                          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                        ),
                        Text(
                          '${(subject.progress * 100).round()}%',
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color: subject.color,
                                fontWeight: FontWeight.w600,
                              ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppDimensions.spacingSm),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(AppDimensions.radiusFull),
                      child: LinearProgressIndicator(
                        value: subject.progress,
                        minHeight: 6,
                        backgroundColor: AppColors.divider,
                        color: subject.color,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          )
          .toList(),
    );
  }
}

class _StudySubject {
  const _StudySubject(this.name, this.progress, this.color);

  final String name;
  final double progress;
  final Color color;
}

class _ContinueLearningSection extends StatelessWidget {
  const _ContinueLearningSection();

  static const _courses = [
    _Course(
      title: 'Calculus I',
      subtitle: 'Chapter 5: Integrals',
      progress: 0.65,
      icon: Icons.functions_rounded,
      color: AppColors.primary,
    ),
    _Course(
      title: 'Organic Chemistry',
      subtitle: 'Unit 3: Reactions',
      progress: 0.40,
      icon: Icons.science_outlined,
      color: AppColors.secondary,
    ),
    _Course(
      title: 'World History',
      subtitle: 'Module 2: Modern Era',
      progress: 0.78,
      icon: Icons.public_rounded,
      color: AppColors.accent,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final cardWidth = ResponsiveUtils.isTablet(context) ? 240.0 : 200.0;

    return SizedBox(
      height: 148,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: _courses.length,
        separatorBuilder: (_, __) => const SizedBox(width: AppDimensions.spacingMd),
        itemBuilder: (context, index) {
          final course = _courses[index];
          return SizedBox(
            width: cardWidth,
            child: AppCard(
              onTap: () => context.push(RouteNames.quiz),
              padding: const EdgeInsets.all(AppDimensions.spacingLg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(AppDimensions.spacingSm),
                        decoration: BoxDecoration(
                          color: course.color.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
                        ),
                        child: Icon(course.icon, color: course.color, size: 20),
                      ),
                      const Spacer(),
                      Text(
                        '${(course.progress * 100).round()}%',
                        style: Theme.of(context).textTheme.labelMedium?.copyWith(
                              color: course.color,
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  Text(
                    course.title,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: AppDimensions.spacingXs),
                  Text(
                    course.subtitle,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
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

class _Course {
  const _Course({
    required this.title,
    required this.subtitle,
    required this.progress,
    required this.icon,
    required this.color,
  });

  final String title;
  final String subtitle;
  final double progress;
  final IconData icon;
  final Color color;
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
        childAspectRatio: 1.05,
      ),
      itemCount: actions.length,
      itemBuilder: (context, index) {
        final action = actions[index];
        return AppCard(
          onTap: () => context.push(action.route),
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimensions.spacingSm,
            vertical: AppDimensions.spacingMd,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(AppDimensions.spacingMd),
                decoration: BoxDecoration(
                  color: action.color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
                ),
                child: Icon(action.icon, color: action.color, size: AppDimensions.iconMd),
              ),
              const SizedBox(height: AppDimensions.spacingSm),
              Text(
                action.label,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                textAlign: TextAlign.center,
                maxLines: 2,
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
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppDimensions.spacingLg,
                      vertical: AppDimensions.spacingMd,
                    ),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 20,
                          backgroundColor: AppColors.primary.withValues(alpha: 0.12),
                          child: const Icon(
                            Icons.chat_bubble_outline,
                            color: AppColors.primary,
                            size: 20,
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
                                      fontWeight: FontWeight.w600,
                                    ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              if (chat.preview != null) ...[
                                const SizedBox(height: AppDimensions.spacingXs),
                                Text(
                                  chat.preview!,
                                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                        color: AppColors.textSecondary,
                                      ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ],
                          ),
                        ),
                        Text(
                          _formatRelativeTime(chat.updatedAt),
                          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                color: AppColors.textSecondary,
                              ),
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
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppDimensions.spacingLg,
                      vertical: AppDimensions.spacingMd,
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: (note.labelColor ?? AppColors.primary)
                                .withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
                          ),
                          child: Icon(
                            Icons.note_alt_outlined,
                            color: note.labelColor ?? AppColors.primary,
                            size: 20,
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
                                      fontWeight: FontWeight.w600,
                                    ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: AppDimensions.spacingXs),
                              Text(
                                note.content,
                                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: AppColors.textSecondary,
                                    ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                        Text(
                          _formatRelativeTime(note.updatedAt),
                          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                color: AppColors.textSecondary,
                              ),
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
