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

/// Chat conversation screen with markdown AI responses and message input.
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
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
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
      await Future<void>.delayed(const Duration(milliseconds: 30));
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
      appBar: LearnixAppBar(title: l10n.aiChat, showBack: true),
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
                    title: l10n.emptyStateTitle,
                    subtitle: l10n.typeMessage,
                    icon: Icons.smart_toy_outlined,
                  );
                }

                final visible = _visibleMessages(messages);
                _scrollToBottom();

                return ListView.builder(
                  controller: _scrollController,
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

    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(
          AppDimensions.spacingMd,
          AppDimensions.spacingSm,
          AppDimensions.spacingMd,
          AppDimensions.spacingMd,
        ),
        decoration: BoxDecoration(
          color: Theme.of(context).scaffoldBackgroundColor,
          border: Border(
            top: BorderSide(
              color: Theme.of(context).brightness == Brightness.dark
                  ? AppColors.dividerDark
                  : AppColors.divider,
            ),
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            _InputIconButton(
              icon: Icons.mic_outlined,
              tooltip: l10n.voiceInput,
              onTap: () {},
            ),
            _InputIconButton(
              icon: Icons.image_outlined,
              tooltip: l10n.uploadImage,
              onTap: () {},
            ),
            _InputIconButton(
              icon: Icons.picture_as_pdf_outlined,
              tooltip: l10n.uploadPdf,
              onTap: () {},
            ),
            Expanded(
              child: TextField(
                controller: controller,
                maxLines: 4,
                minLines: 1,
                textInputAction: TextInputAction.send,
                onSubmitted: (_) => onSend(),
                decoration: InputDecoration(
                  hintText: hint,
                  filled: true,
                  fillColor: Theme.of(context).cardTheme.color,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: AppDimensions.spacingMd,
                    vertical: AppDimensions.spacingSm,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
            const SizedBox(width: AppDimensions.spacingSm),
            IconButton.filled(
              onPressed: isSending ? null : onSend,
              icon: isSending
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.send),
            ),
          ],
        ),
      ),
    );
  }
}

class _InputIconButton extends StatelessWidget {
  const _InputIconButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onTap,
      tooltip: tooltip,
      icon: Icon(icon, color: AppColors.textSecondary),
      visualDensity: VisualDensity.compact,
    );
  }
}
