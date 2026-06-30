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
import '../../models/chat_model.dart';
import '../../repositories/chat_repository.dart';

/// Chat list with search, pinned section, and new-chat FAB.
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
    final chat = await ref.read(chatRepositoryProvider).createChat(l10n.newChat);
    ref.invalidate(chatsProvider);
    if (!mounted) return;
    context.push('${RouteNames.chat}/${chat.id}');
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

    return Scaffold(
      appBar: LearnixAppBar(title: l10n.chat),
      floatingActionButton: LearnixFab(
        onPressed: _createChat,
        icon: Icons.chat_bubble_outline,
        label: l10n.newChat,
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppDimensions.spacingLg,
              AppDimensions.spacingMd,
              AppDimensions.spacingLg,
              AppDimensions.spacingSm,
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
                    icon: Icons.chat_bubble_outline,
                    actionLabel: _query.isEmpty ? l10n.newChat : null,
                    onAction: _query.isEmpty ? _createChat : null,
                  );
                }

                final pinned = filtered.where((c) => c.isPinned).toList();
                final recent = filtered.where((c) => !c.isPinned).toList();

                return RefreshIndicator(
                  onRefresh: () async => ref.invalidate(chatsProvider),
                  child: ListView(
                    padding: const EdgeInsets.only(
                      left: AppDimensions.spacingLg,
                      right: AppDimensions.spacingLg,
                      bottom: AppDimensions.spacing3xl + AppDimensions.fabSize,
                    ),
                    children: [
                      if (pinned.isNotEmpty) ...[
                        _SectionHeader(title: l10n.pinnedChats),
                        ...pinned.map((chat) => _ChatListTile(chat: chat)),
                        const SizedBox(height: AppDimensions.spacingMd),
                      ],
                      if (recent.isNotEmpty) ...[
                        if (pinned.isNotEmpty)
                          _SectionHeader(title: l10n.recentChats),
                        ...recent.map((chat) => _ChatListTile(chat: chat)),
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
        top: AppDimensions.spacingSm,
        bottom: AppDimensions.spacingSm,
      ),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleSmall?.copyWith(
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w600,
            ),
      ),
    );
  }
}

class _ChatListTile extends StatelessWidget {
  const _ChatListTile({required this.chat});

  final ChatModel chat;

  @override
  Widget build(BuildContext context) {
    final timeLabel = _formatTime(chat.updatedAt);

    return Card(
      margin: const EdgeInsets.only(bottom: AppDimensions.spacingSm),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppDimensions.spacingLg,
          vertical: AppDimensions.spacingXs,
        ),
        leading: CircleAvatar(
          backgroundColor: AppColors.primary.withValues(alpha: 0.12),
          child: Icon(
            chat.isPinned ? Icons.push_pin : Icons.chat_outlined,
            color: AppColors.primary,
            size: AppDimensions.iconSm,
          ),
        ),
        title: Text(
          chat.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: chat.preview != null
            ? Text(
                chat.preview!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              )
            : null,
        trailing: Text(
          timeLabel,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AppColors.textSecondary,
              ),
        ),
        onTap: () => context.push('${RouteNames.chat}/${chat.id}'),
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
