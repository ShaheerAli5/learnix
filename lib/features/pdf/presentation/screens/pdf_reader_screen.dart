import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:learnix/l10n/app_localizations.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/utils/extensions.dart';
import '../../../../core/widgets/app_bar_widget.dart';
import '../../../../core/widgets/app_search_bar.dart';
import '../../../../core/widgets/state_widgets.dart';
import '../../providers/pdf_provider.dart';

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
  int _totalPages = 1;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final pdfAsync = ref.watch(pdfDetailProvider(widget.pdfId));

    return pdfAsync.when(
      data: (pdf) {
        final title = pdf['title'] as String? ?? 'Document';
        _totalPages = pdf['totalPages'] as int? ?? 10; // Mock total pages if not provided

        return Scaffold(
          appBar: LearnixAppBar(
            title: title,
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
                      child: Center(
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
                          ],
                        ),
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
            onPressed: () {},
            icon: const Icon(Icons.chat_bubble_outline),
            label: Text(l10n.aiChatWithPdf),
          ),
        );
      },
      loading: () => Scaffold(
        appBar: LearnixAppBar(title: l10n.loading, showBack: true),
        body: const Center(child: CircularProgressIndicator()),
      ),
      error: (error, stack) => Scaffold(
        appBar: LearnixAppBar(title: 'Error', showBack: true),
        body: ErrorState(
          message: error.toString(),
          onRetry: () => ref.refresh(pdfDetailProvider(widget.pdfId)),
        ),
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
