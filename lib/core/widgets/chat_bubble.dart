import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';

import '../constants/app_colors.dart';
import '../constants/app_dimensions.dart';

/// Chat message bubble with markdown support.
class ChatBubble extends StatelessWidget {
  const ChatBubble({
    super.key,
    required this.message,
    required this.isUser,
    this.isTyping = false,
    this.onCopy,
    this.onShare,
    this.onEdit,
    this.onDelete,
    this.onRegenerate,
  });

  final String message;
  final bool isUser;
  final bool isTyping;
  final VoidCallback? onCopy;
  final VoidCallback? onShare;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final VoidCallback? onRegenerate;

  @override
  Widget build(BuildContext context) {
    final alignment = isUser ? Alignment.centerRight : Alignment.centerLeft;
    final bgColor = isUser
        ? AppColors.primary
        : Theme.of(context).cardTheme.color;
    final textColor = isUser ? Colors.white : null;

    return Align(
      alignment: alignment,
      child: Container(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.sizeOf(context).width * 0.8,
        ),
        margin: const EdgeInsets.symmetric(
          vertical: AppDimensions.spacingXs,
          horizontal: AppDimensions.spacingLg,
        ),
        padding: const EdgeInsets.all(AppDimensions.spacingMd),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(AppDimensions.radiusMd),
            topRight: const Radius.circular(AppDimensions.radiusMd),
            bottomLeft: Radius.circular(isUser ? AppDimensions.radiusMd : 4),
            bottomRight: Radius.circular(isUser ? 4 : AppDimensions.radiusMd),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (isTyping)
              _TypingIndicator(color: textColor ?? AppColors.textSecondary)
            else if (isUser)
              Text(message, style: TextStyle(color: textColor))
            else
              MarkdownBody(
                data: message,
                selectable: true,
                styleSheet: MarkdownStyleSheet(
                  p: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
            if (!isUser && !isTyping && _hasActions)
              _MessageActions(
                onCopy: onCopy,
                onShare: onShare,
                onEdit: onEdit,
                onDelete: onDelete,
                onRegenerate: onRegenerate,
              ),
          ],
        ),
      ),
    );
  }

  bool get _hasActions =>
      onCopy != null ||
      onShare != null ||
      onEdit != null ||
      onDelete != null ||
      onRegenerate != null;
}

class _TypingIndicator extends StatefulWidget {
  const _TypingIndicator({required this.color});

  final Color color;

  @override
  State<_TypingIndicator> createState() => _TypingIndicatorState();
}

class _TypingIndicatorState extends State<_TypingIndicator>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(3, (i) {
        return AnimatedBuilder(
          animation: _controller,
          builder: (_, __) {
            final delay = i * 0.2;
            final value = (_controller.value + delay) % 1.0;
            return Container(
              margin: const EdgeInsets.symmetric(horizontal: 2),
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: widget.color.withValues(alpha: 0.3 + value * 0.7),
                shape: BoxShape.circle,
              ),
            );
          },
        );
      }),
    );
  }
}

class _MessageActions extends StatelessWidget {
  const _MessageActions({
    this.onCopy,
    this.onShare,
    this.onEdit,
    this.onDelete,
    this.onRegenerate,
  });

  final VoidCallback? onCopy;
  final VoidCallback? onShare;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final VoidCallback? onRegenerate;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: AppDimensions.spacingSm),
      child: Wrap(
        spacing: AppDimensions.spacingXs,
        children: [
          if (onCopy != null)
            _ActionChip(icon: Icons.copy, onTap: onCopy!),
          if (onShare != null)
            _ActionChip(icon: Icons.share, onTap: onShare!),
          if (onEdit != null)
            _ActionChip(icon: Icons.edit, onTap: onEdit!),
          if (onDelete != null)
            _ActionChip(icon: Icons.delete_outline, onTap: onDelete!),
          if (onRegenerate != null)
            _ActionChip(icon: Icons.refresh, onTap: onRegenerate!),
        ],
      ),
    );
  }
}

class _ActionChip extends StatelessWidget {
  const _ActionChip({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppDimensions.radiusXs),
      child: Padding(
        padding: const EdgeInsets.all(AppDimensions.spacingXs),
        child: Icon(icon, size: 16, color: AppColors.textSecondary),
      ),
    );
  }
}
