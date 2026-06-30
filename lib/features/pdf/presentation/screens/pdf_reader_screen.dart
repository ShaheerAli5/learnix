import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:learnix/l10n/app_localizations.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/utils/extensions.dart';
import '../../../../core/widgets/app_bar_widget.dart';
import '../../../../core/widgets/app_search_bar.dart';

/// PDF reader with toolbar actions and placeholder viewer.
class PdfReaderScreen extends ConsumerStatefulWidget {
  const PdfReaderScreen({super.key, required this.pdfId});

  final String pdfId;

  @override
  ConsumerState<PdfReaderScreen> createState() => _PdfReaderScreenState();
}

class _PdfReaderScreenState extends ConsumerState<PdfReaderScreen> {
  bool _bookmarked = false;
  bool _highlightMode = false;
  bool _showSearch = false;
  int _currentPage = 1;
  static const _totalPages = 24;

  static const _mockTitles = {
    'demo': 'Biology Textbook — Chapter 3',
    'notes-1': 'Lecture Notes — Organic Chemistry',
    'paper-2': 'Research Paper — Machine Learning',
  };

  String get _title => _mockTitles[widget.pdfId] ?? 'Document ${widget.pdfId}';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: LearnixAppBar(
        title: _title,
        showBack: true,
        actions: [
          IconButton(
            icon: Icon(
              _bookmarked ? Icons.bookmark : Icons.bookmark_outline,
              color: _bookmarked ? AppColors.warning : null,
            ),
            tooltip: l10n.bookmark,
            onPressed: () {
              setState(() => _bookmarked = !_bookmarked);
              context.showSnack(_bookmarked ? l10n.bookmark : l10n.bookmark);
            },
          ),
          IconButton(
            icon: Icon(
              Icons.highlight,
              color: _highlightMode ? AppColors.accent : null,
            ),
            tooltip: l10n.highlight,
            onPressed: () => setState(() => _highlightMode = !_highlightMode),
          ),
          IconButton(
            icon: const Icon(Icons.search),
            tooltip: l10n.search,
            onPressed: () => setState(() => _showSearch = !_showSearch),
          ),
          IconButton(
            icon: const Icon(Icons.smart_toy_outlined),
            tooltip: l10n.aiChatWithPdf,
            onPressed: () => context.showSnack(l10n.aiChatWithPdf),
          ),
        ],
      ),
      body: Column(
        children: [
          if (_showSearch)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppDimensions.spacingLg,
                0,
                AppDimensions.spacingLg,
                AppDimensions.spacingMd,
              ),
              child: AppSearchBar(
                hint: l10n.search,
                onChanged: (_) {},
              ),
            ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimensions.spacingLg,
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
                child: Container(
                  color: isDark ? AppColors.surfaceDark : Colors.grey.shade100,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.picture_as_pdf,
                              size: 64,
                              color: AppColors.error.withValues(alpha: 0.7),
                            ),
                            const SizedBox(height: AppDimensions.spacingMd),
                            Text(
                              l10n.pdfReader,
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            const SizedBox(height: AppDimensions.spacingSm),
                            Text(
                              'Page $_currentPage of $_totalPages',
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: AppColors.textSecondary,
                                  ),
                            ),
                            if (_highlightMode) ...[
                              const SizedBox(height: AppDimensions.spacingLg),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppDimensions.spacingMd,
                                  vertical: AppDimensions.spacingSm,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.warning.withValues(alpha: 0.2),
                                  borderRadius:
                                      BorderRadius.circular(AppDimensions.radiusXs),
                                ),
                                child: Text(
                                  l10n.highlight,
                                  style: const TextStyle(color: AppColors.warning),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      if (_highlightMode)
                        Positioned(
                          left: 40,
                          top: 120,
                          right: 40,
                          child: Container(
                            height: 20,
                            decoration: BoxDecoration(
                              color: AppColors.warning.withValues(alpha: 0.35),
                              borderRadius:
                                  BorderRadius.circular(AppDimensions.radiusXs),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          _PdfToolbar(
            currentPage: _currentPage,
            totalPages: _totalPages,
            onPrevious: _currentPage > 1
                ? () => setState(() => _currentPage--)
                : null,
            onNext: _currentPage < _totalPages
                ? () => setState(() => _currentPage++)
                : null,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.showSnack(l10n.aiChatWithPdf),
        icon: const Icon(Icons.chat_bubble_outline),
        label: Text(l10n.aiChatWithPdf),
      ),
    );
  }
}

class _PdfToolbar extends StatelessWidget {
  const _PdfToolbar({
    required this.currentPage,
    required this.totalPages,
    this.onPrevious,
    this.onNext,
  });

  final int currentPage;
  final int totalPages;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.spacingLg,
        vertical: AppDimensions.spacingMd,
      ),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        border: Border(
          top: BorderSide(color: Theme.of(context).dividerColor),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            IconButton(
              onPressed: onPrevious,
              icon: const Icon(Icons.chevron_left),
            ),
            Expanded(
              child: Slider(
                value: currentPage.toDouble(),
                min: 1,
                max: totalPages.toDouble(),
                divisions: totalPages - 1,
                label: '$currentPage',
                onChanged: (v) {},
              ),
            ),
            Text(
              '$currentPage / $totalPages',
              style: Theme.of(context).textTheme.labelLarge,
            ),
            IconButton(
              onPressed: onNext,
              icon: const Icon(Icons.chevron_right),
            ),
          ],
        ),
      ),
    );
  }
}
