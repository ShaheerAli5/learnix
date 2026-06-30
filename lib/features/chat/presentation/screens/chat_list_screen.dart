import 'package:flutter/material.dart' hide ErrorWidget;
import 'package:learnix/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/routes/route_names.dart';
import '../../../../core/widgets/app_bar_widget.dart';
import '../../../../core/widgets/app_search_bar.dart';
import '../../../../core/widgets/shimmer_widgets.dart';
import '../../../../core/widgets/state_widgets.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/feedback_widgets.dart';
import '../../models/chat_model.dart';
import '../../repositories/chat_repository.dart';


/// Premium Chat list with modern UI and smooth interactions.
class ChatListScreen extends ConsumerStatefulWidget {
  const ChatListScreen({super.key});

  @override
  ConsumerState<ChatListScreen> createState() => _ChatListScreenState();
}

class _ChatListScreenState extends ConsumerState<ChatListScreen> {
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _createChat() async {
    final l10n = AppLocalizations.of(context)!;
    try {
      final chat = await ref.read(chatRepositoryProvider).createChat(l10n.newChat);
      ref.invalidate(chatsProvider);
      if (!mounted) return;
      context.push('${RouteNames.chat}/${chat.id}');
      FeedbackManager.showSuccess(context, title: 'Chat Created');
    } catch (e) {
      if (mounted) FeedbackManager.showError(context, title: 'Error', message: e.toString());
    }
  }

  Future<void> _deleteChat(String id) async {
    FeedbackManager.showWarning(
      context,
      title: 'Delete Chat?',
      message: 'Are you sure you want to delete this conversation?',
      confirmLabel: 'Delete',
      onConfirm: () async {
        try {
          await ref.read(chatRepositoryProvider).deleteChat(id);
          ref.invalidate(chatsProvider);
          if (mounted) FeedbackManager.showSuccess(context, title: 'Chat Deleted');
        } catch (e) {
          if (mounted) FeedbackManager.showError(context, title: 'Error', message: e.toString());
        }
      },
    );
  }

  List<ChatModel> _filterChats(List<ChatModel> chats) {
    if (_query.isEmpty) return chats;
    final lower = _query.toLowerCase();
    return chats.where((c) {
      return c.title.toLowerCase().contains(lower) ||
          (c.preview?.toLowerCase().contains(lower) ?? false);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final chatsAsync = ref.watch(chatsProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: LearnixAppBar(
        title: l10n.chat,
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle_outline_rounded, size: 28),
            onPressed: _createChat,
            color: AppColors.primary,
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimensions.spacingLg,
              vertical: AppDimensions.spacingMd,
            ),
            child: AppSearchBar(
              controller: _searchController,
              hint: l10n.searchChats,
              onChanged: (value) => setState(() => _query = value.trim()),
            ),
          ),
          Expanded(
            child: chatsAsync.when(
              loading: () => const SkeletonLoader(),
              error: (error, _) => AppErrorWidget(
                message: l10n.somethingWentWrong,
                onRetry: () => ref.invalidate(chatsProvider),
              ),
              data: (chats) {
                final filtered = _filterChats(chats);
                if (filtered.isEmpty) {
                  return EmptyStateWidget(
                    title: _query.isEmpty ? l10n.emptyStateTitle : l10n.noResults,
                    subtitle: _query.isEmpty ? l10n.emptyStateSubtitle : null,
                    icon: Icons.chat_bubble_outline_rounded,
                    actionLabel: _query.isEmpty ? l10n.newChat : null,
                    onAction: _query.isEmpty ? _createChat : null,
                  );
                }

                final pinned = filtered.where((c) => c.isPinned).toList();
                final recent = filtered.where((c) => !c.isPinned).toList();

                return RefreshIndicator(
                  onRefresh: () async => ref.invalidate(chatsProvider),
                  child: ListView(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.only(
                      left: AppDimensions.spacingLg,
                      right: AppDimensions.spacingLg,
                      bottom: 120,
                    ),
                    children: [
                      if (pinned.isNotEmpty) ...[
                        _SectionHeader(title: l10n.pinnedChats),
                        ...pinned.map((chat) => _ChatListCard(
                              chat: chat,
                              onDelete: () => _deleteChat(chat.id),
                            )),
                        const SizedBox(height: AppDimensions.spacingLg),
                      ],
                      if (recent.isNotEmpty) ...[
                        if (pinned.isNotEmpty)
                          _SectionHeader(title: l10n.recentChats),
                        ...recent.map((chat) => _ChatListCard(
                              chat: chat,
                              onDelete: () => _deleteChat(chat.id),
                            )),
                      ],
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(
        top: AppDimensions.spacingMd,
        bottom: AppDimensions.spacingMd,
        left: 4,
      ),
      child: Text(
        title,
        style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.5,
            ),
      ),
    );
  }
}

class _ChatListCard extends StatelessWidget {
  const _ChatListCard({required this.chat, required this.onDelete});

  final ChatModel chat;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final timeLabel = _formatTime(chat.updatedAt);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.only(bottom: AppDimensions.spacingMd),
      child: AppCard(
        onTap: () => context.push('${RouteNames.chat}/${chat.id}'),
        onLongPress: onDelete,
        padding: const EdgeInsets.all(AppDimensions.spacingLg),
        child: Row(
          children: [
            Stack(
              alignment: Alignment.bottomRight,
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    gradient: AppColors.primaryGradient,
                    borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
                  ),
                  child: const Icon(
                    Icons.auto_awesome_rounded,
                    color: Colors.white,
                    size: 24,
                  ),
                ),
                if (chat.isPinned)
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: AppColors.accent,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: isDark ? AppColors.surfaceDark : Colors.white,
                        width: 2,
                      ),
                    ),
                    child: const Icon(Icons.push_pin_rounded, size: 10, color: Colors.white),
                  ),
              ],
            ),
            const SizedBox(width: AppDimensions.spacingLg),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          chat.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.2,
                              ),
                        ),
                      ),
                      Text(
                        timeLabel,
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: AppColors.textSecondary,
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    chat.preview ?? 'Start a new conversation...',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.textSecondary,
                          fontWeight: FontWeight.w500,
                        ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppDimensions.spacingSm),
            const Icon(
              Icons.chevron_right_rounded,
              size: 20,
              color: AppColors.textSecondary,
            ),
          ],
        ),
      ),
    );
  }

  String _formatTime(DateTime date) {
    final now = DateTime.now();
    if (now.difference(date).inDays == 0) {
      return DateFormat.jm().format(date);
    }
    if (now.difference(date).inDays < 7) {
      return DateFormat.E().format(date);
    }
    return DateFormat.MMMd().format(date);
  }
}
