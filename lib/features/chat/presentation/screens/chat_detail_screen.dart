import 'package:flutter/material.dart' hide ErrorWidget;
import 'package:flutter/services.dart';
import 'package:learnix/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/widgets/app_bar_widget.dart';
import '../../../../core/widgets/chat_bubble.dart';
import '../../../../core/widgets/dialogs.dart';
import '../../../../core/widgets/shimmer_widgets.dart';
import '../../../../core/widgets/state_widgets.dart';
import '../../models/chat_model.dart';
import '../../repositories/chat_repository.dart';

/// Premium Chat conversation screen with refined UI and smooth interactions.
class ChatDetailScreen extends ConsumerStatefulWidget {
  const ChatDetailScreen({super.key, required this.chatId});

  final String chatId;

  @override
  ConsumerState<ChatDetailScreen> createState() => _ChatDetailScreenState();
}

class _ChatDetailScreenState extends ConsumerState<ChatDetailScreen> {
  final _messageController = TextEditingController();
  final _scrollController = ScrollController();
  bool _isSending = false;
  String? _streamingMessageId;
  String _streamingContent = '';

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutQuart,
      );
    });
  }

  Future<void> _copyMessage(String content) async {
    final l10n = AppLocalizations.of(context)!;
    await Clipboard.setData(ClipboardData(text: content));
    if (!mounted) return;
    AppSnackBar.show(context, l10n.success);
  }

  Future<void> _shareMessage(String content) async {
    final l10n = AppLocalizations.of(context)!;
    await Share.share(content);
    if (!mounted) return;
    AppSnackBar.show(context, l10n.share);
  }

  Future<void> _simulateStreaming(String fullText) async {
    setState(() {
      _streamingMessageId = 'streaming';
      _streamingContent = '';
    });
    _scrollToBottom();

    const chunkSize = 4;
    for (var i = 0; i < fullText.length; i += chunkSize) {
      if (!mounted) return;
      await Future<void>.delayed(const Duration(milliseconds: 20));
      setState(() {
        _streamingContent = fullText.substring(
          0,
          (i + chunkSize).clamp(0, fullText.length),
        );
      });
      _scrollToBottom();
    }

    if (mounted) {
      setState(() {
        _streamingMessageId = null;
        _streamingContent = '';
      });
    }
  }

  Future<void> _sendMessage() async {
    final content = _messageController.text.trim();
    if (content.isEmpty || _isSending) return;

    setState(() => _isSending = true);
    _messageController.clear();

    try {
      final aiMsg = await ref
          .read(chatRepositoryProvider)
          .sendMessage(widget.chatId, content);
      ref.invalidate(chatMessagesProvider(widget.chatId));
      ref.invalidate(chatsProvider);
      setState(() => _isSending = false);
      await _simulateStreaming(aiMsg.content);
    } finally {
      if (mounted) setState(() => _isSending = false);
    }
  }

  List<ChatMessageModel> _visibleMessages(List<ChatMessageModel> messages) {
    if (_streamingMessageId == null || messages.isEmpty) return messages;
    final last = messages.last;
    if (!last.isUser) {
      return messages.sublist(0, messages.length - 1);
    }
    return messages;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final messagesAsync = ref.watch(chatMessagesProvider(widget.chatId));

    return Scaffold(
      appBar: LearnixAppBar(
        title: l10n.aiChat, 
        showBack: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.more_vert_rounded),
            onPressed: () {},
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: messagesAsync.when(
              loading: () => const SkeletonLoader(itemCount: 4),
              error: (error, _) => AppErrorWidget(
                message: l10n.somethingWentWrong,
                onRetry: () => ref.invalidate(chatMessagesProvider(widget.chatId)),
              ),
              data: (messages) {
                if (messages.isEmpty &&
                    _streamingMessageId == null &&
                    !_isSending) {
                  return EmptyStateWidget(
                    title: 'How can I help you today?',
                    subtitle: 'Ask me anything about your courses or notes',
                    icon: Icons.auto_awesome_rounded,
                  );
                }

                final visible = _visibleMessages(messages);
                _scrollToBottom();

                return ListView.builder(
                  controller: _scrollController,
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.symmetric(
                    vertical: AppDimensions.spacingMd,
                  ),
                  itemCount: visible.length +
                      (_streamingMessageId != null ? 1 : 0) +
                      (_isSending ? 1 : 0),
                  itemBuilder: (context, index) {
                    if (index < visible.length) {
                      final message = visible[index];
                      return ChatBubble(
                        message: message.content,
                        isUser: message.isUser,
                        onCopy: message.isUser
                            ? null
                            : () => _copyMessage(message.content),
                        onShare: message.isUser
                            ? null
                            : () => _shareMessage(message.content),
                      );
                    }

                    final streamingIndex = visible.length;
                    if (_streamingMessageId != null && index == streamingIndex) {
                      return ChatBubble(
                        message: _streamingContent,
                        isUser: false,
                        onCopy: _streamingContent.isEmpty
                            ? null
                            : () => _copyMessage(_streamingContent),
                        onShare: _streamingContent.isEmpty
                            ? null
                            : () => _shareMessage(_streamingContent),
                      );
                    }

                    return const ChatBubble(
                      message: '',
                      isUser: false,
                      isTyping: true,
                    );
                  },
                );
              },
            ),
          ),
          _ChatInputBar(
            controller: _messageController,
            isSending: _isSending,
            hint: l10n.typeMessage,
            onSend: _sendMessage,
          ),
        ],
      ),
    );
  }
}

class _ChatInputBar extends StatelessWidget {
  const _ChatInputBar({
    required this.controller,
    required this.isSending,
    required this.hint,
    required this.onSend,
  });

  final TextEditingController controller;
  final bool isSending;
  final String hint;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: EdgeInsets.fromLTRB(
        AppDimensions.spacingMd,
        AppDimensions.spacingSm,
        AppDimensions.spacingMd,
        MediaQuery.of(context).padding.bottom + AppDimensions.spacingMd,
      ),
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceDark : Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(AppDimensions.radiusXl)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              _ActionIcon(icon: Icons.mic_rounded, onTap: () {}),
              _ActionIcon(icon: Icons.image_rounded, onTap: () {}),
              _ActionIcon(icon: Icons.attach_file_rounded, onTap: () {}),
              const Spacer(),
              const Text(
                'GPT-4o',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textSecondary,
                  letterSpacing: 1,
                ),
              ),
              const SizedBox(width: 8),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.darkBackground : AppColors.background,
                    borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
                    border: Border.all(
                      color: isDark ? AppColors.dividerDark : AppColors.divider,
                      width: 1,
                    ),
                  ),
                  child: TextField(
                    controller: controller,
                    maxLines: 5,
                    minLines: 1,
                    textInputAction: TextInputAction.send,
                    onSubmitted: (_) => onSend(),
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
                    decoration: InputDecoration(
                      hintText: hint,
                      hintStyle: const TextStyle(color: AppColors.textSecondary),
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              GestureDetector(
                onTap: isSending ? null : onSend,
                child: Container(
                  height: 48,
                  width: 48,
                  decoration: BoxDecoration(
                    gradient: AppColors.primaryGradient,
                    borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withValues(alpha: 0.3),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Center(
                    child: isSending
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.arrow_upward_rounded, color: Colors.white, size: 24),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ActionIcon extends StatelessWidget {
  const _ActionIcon({required this.icon, required this.onTap});
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: Icon(icon, color: AppColors.textSecondary, size: 20),
      onPressed: onTap,
      visualDensity: VisualDensity.compact,
      splashRadius: 20,
    );
  }
}
