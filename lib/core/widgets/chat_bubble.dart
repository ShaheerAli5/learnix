import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';

import '../constants/app_colors.dart';
import '../constants/app_dimensions.dart';

/// Premium Chat message bubble with markdown support and elegant styling.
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final alignment = isUser ? Alignment.centerRight : Alignment.centerLeft;
    
    return Align(
      alignment: alignment,
      child: Column(
        crossAxisAlignment: isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          Container(
            constraints: BoxConstraints(
              maxWidth: MediaQuery.sizeOf(context).width * 0.8,
            ),
            margin: EdgeInsets.only(
              top: AppDimensions.spacingSm,
              bottom: 4,
              left: isUser ? AppDimensions.spacing3xl : AppDimensions.spacingLg,
              right: isUser ? AppDimensions.spacingLg : AppDimensions.spacing3xl,
            ),
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimensions.spacingLg,
              vertical: AppDimensions.spacingMd,
            ),
            decoration: BoxDecoration(
              gradient: isUser ? AppColors.primaryGradient : null,
              color: isUser 
                  ? null 
                  : (isDark ? AppColors.surfaceDark : Colors.white),
              borderRadius: BorderRadius.only(
                topLeft: const Radius.circular(AppDimensions.radiusLg),
                topRight: const Radius.circular(AppDimensions.radiusLg),
                bottomLeft: Radius.circular(isUser ? AppDimensions.radiusLg : 4),
                bottomRight: Radius.circular(isUser ? 4 : AppDimensions.radiusLg),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
              border: !isUser ? Border.all(
                color: isDark ? AppColors.dividerDark : AppColors.divider,
                width: 1,
              ) : null,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (isTyping)
                  _TypingIndicator(color: isDark ? Colors.white : AppColors.primary)
                else if (isUser)
                  Text(
                    message,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                    ),
                  )
                else
                  MarkdownBody(
                    data: message,
                    selectable: true,
                    styleSheet: MarkdownStyleSheet(
                      p: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontSize: 15,
                        height: 1.5,
                      ),
                      listBullet: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ),
              ],
            ),
          ),
          if (!isUser && !isTyping && _hasActions)
            Padding(
              padding: const EdgeInsets.only(left: AppDimensions.spacingXl, bottom: AppDimensions.spacingSm),
              child: _MessageActions(
                onCopy: onCopy,
                onShare: onShare,
                onEdit: onEdit,
                onDelete: onDelete,
                onRegenerate: onRegenerate,
              ),
            ),
        ],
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
      duration: const Duration(milliseconds: 1000),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 40,
      height: 20,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: List.generate(3, (i) {
          return AnimatedBuilder(
            animation: _controller,
            builder: (_, __) {
              final delay = i * 0.2;
              final value = Curves.easeInOut.transform((_controller.value + delay) % 1.0);
              return Container(
                width: 6,
                height: 6 + (8 * value),
                decoration: BoxDecoration(
                  color: widget.color.withValues(alpha: 0.4 + (0.6 * value)),
                  borderRadius: BorderRadius.circular(3),
                ),
              );
            },
          );
        }),
      ),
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
    return Wrap(
      spacing: 8,
      children: [
        if (onCopy != null)
          _ActionChip(icon: Icons.copy_rounded, onTap: onCopy!, label: 'Copy'),
        if (onShare != null)
          _ActionChip(icon: Icons.share_rounded, onTap: onShare!, label: 'Share'),
        if (onRegenerate != null)
          _ActionChip(icon: Icons.refresh_rounded, onTap: onRegenerate!, label: 'Retry'),
      ],
    );
  }
}

class _ActionChip extends StatelessWidget {
  const _ActionChip({required this.icon, required this.onTap, required this.label});

  final IconData icon;
  final VoidCallback onTap;
  final String label;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: isDark ? AppColors.surfaceDark : Colors.white,
          borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
          border: Border.all(
            color: isDark ? AppColors.dividerDark : AppColors.divider,
            width: 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: AppColors.textSecondary),
            const SizedBox(width: 4),
            Text(
              label,
              style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
