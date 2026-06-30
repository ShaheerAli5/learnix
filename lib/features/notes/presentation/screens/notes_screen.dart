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
import '../../models/note_model.dart';
import '../../repositories/notes_repository.dart';

/// Premium Notes library with modern grid/list views and folder filters.
class NotesScreen extends ConsumerStatefulWidget {
  const NotesScreen({super.key});

  @override
  ConsumerState<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends ConsumerState<NotesScreen> {
  final _searchController = TextEditingController();
  String _query = '';
  String _selectedFolder = 'all';
  bool _isGridView = true;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<NoteModel> _filterNotes(List<NoteModel> notes) {
    var result = notes;

    if (_selectedFolder != 'all') {
      result = result
          .where((n) => n.tags.contains(_selectedFolder) || n.folderId == _selectedFolder)
          .toList();
    }

    if (_query.isNotEmpty) {
      final lower = _query.toLowerCase();
      result = result.where((n) {
        return n.title.toLowerCase().contains(lower) ||
            n.content.toLowerCase().contains(lower) ||
            n.tags.any((t) => t.toLowerCase().contains(lower));
      }).toList();
    }

    return result;
  }

  Set<String> _collectFolders(List<NoteModel> notes) {
    final folders = <String>{};
    for (final note in notes) {
      folders.addAll(note.tags);
      if (note.folderId != null) folders.add(note.folderId!);
    }
    return folders;
  }

  void _openEditor({String? noteId}) {
    final path = noteId != null
        ? '${RouteNames.noteEditor}?id=$noteId'
        : RouteNames.noteEditor;
    context.push(path);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final notesAsync = ref.watch(notesProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: LearnixAppBar(
        title: l10n.notes,
        actions: [
          IconButton(
            tooltip: _isGridView ? l10n.listView : l10n.gridView,
            onPressed: () => setState(() => _isGridView = !_isGridView),
            icon: Icon(
              _isGridView ? Icons.view_agenda_rounded : Icons.grid_view_rounded,
              color: AppColors.primary,
            ),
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
              hint: l10n.search,
              onChanged: (value) => setState(() => _query = value.trim()),
            ),
          ),
          notesAsync.when(
            loading: () => const SizedBox.shrink(),
            error: (_, __) => const SizedBox.shrink(),
            data: (notes) {
              final folders = _collectFolders(notes).toList()..sort();
              return _FolderChips(
                folders: folders,
                selected: _selectedFolder,
                allLabel: l10n.filterAll,
                onSelected: (value) => setState(() => _selectedFolder = value),
              );
            },
          ),
          const SizedBox(height: AppDimensions.spacingMd),
          Expanded(
            child: notesAsync.when(
              loading: () => const SkeletonLoader(),
              error: (error, _) => AppErrorWidget(
                message: l10n.somethingWentWrong,
                onRetry: () => ref.invalidate(notesProvider),
              ),
              data: (notes) {
                final filtered = _filterNotes(notes);
                if (filtered.isEmpty) {
                  return EmptyStateWidget(
                    title: _query.isEmpty && _selectedFolder == 'all'
                        ? l10n.emptyStateTitle
                        : l10n.noResults,
                    subtitle: _query.isEmpty && _selectedFolder == 'all'
                        ? l10n.emptyStateSubtitle
                        : null,
                    icon: Icons.note_alt_rounded,
                    actionLabel: _query.isEmpty && _selectedFolder == 'all'
                        ? l10n.createNote
                        : null,
                    onAction: _query.isEmpty && _selectedFolder == 'all'
                        ? () => _openEditor()
                        : null,
                  );
                }

                return RefreshIndicator(
                  onRefresh: () async => ref.invalidate(notesProvider),
                  child: _isGridView
                      ? _NotesGrid(
                          notes: filtered,
                          onTap: (note) => _openEditor(noteId: note.id),
                        )
                      : _NotesList(
                          notes: filtered,
                          onTap: (note) => _openEditor(noteId: note.id),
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

class _FolderChips extends StatelessWidget {
  const _FolderChips({
    required this.folders,
    required this.selected,
    required this.allLabel,
    required this.onSelected,
  });

  final List<String> folders;
  final String selected;
  final String allLabel;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    final items = ['all', ...folders];
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return SizedBox(
      height: 48,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: AppDimensions.spacingLg),
        itemCount: items.length,
        separatorBuilder: (_, __) => const SizedBox(width: AppDimensions.spacingSm),
        itemBuilder: (context, index) {
          final value = items[index];
          final label = value == 'all' ? allLabel : value;
          final isSelected = selected == value;

          return ChoiceChip(
            label: Text(label),
            selected: isSelected,
            onSelected: (_) => onSelected(value),
            selectedColor: AppColors.primary,
            labelStyle: TextStyle(
              color: isSelected ? Colors.white : (isDark ? Colors.white : AppColors.textPrimary),
              fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
              fontSize: 13,
            ),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppDimensions.radiusFull),
              side: BorderSide(
                color: isSelected ? Colors.transparent : (isDark ? AppColors.dividerDark : AppColors.divider),
              ),
            ),
            showCheckmark: false,
            backgroundColor: isDark ? AppColors.surfaceDark : Colors.white,
          );
        },
      ),
    );
  }
}

class _NotesGrid extends StatelessWidget {
  const _NotesGrid({required this.notes, required this.onTap});

  final List<NoteModel> notes;
  final ValueChanged<NoteModel> onTap;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(
        AppDimensions.spacingLg,
        AppDimensions.spacingMd,
        AppDimensions.spacingLg,
        140,
      ),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: AppDimensions.spacingMd,
        mainAxisSpacing: AppDimensions.spacingMd,
        childAspectRatio: 0.8,
      ),
      itemCount: notes.length,
      itemBuilder: (context, index) => _NoteCard(
        note: notes[index],
        onTap: () => onTap(notes[index]),
      ),
    );
  }
}

class _NotesList extends StatelessWidget {
  const _NotesList({required this.notes, required this.onTap});

  final List<NoteModel> notes;
  final ValueChanged<NoteModel> onTap;

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(
        AppDimensions.spacingLg,
        AppDimensions.spacingMd,
        AppDimensions.spacingLg,
        140,
      ),
      itemCount: notes.length,
      itemBuilder: (context, index) => _NoteListTile(
        note: notes[index],
        onTap: () => onTap(notes[index]),
      ),
    );
  }
}

class _NoteCard extends StatelessWidget {
  const _NoteCard({required this.note, required this.onTap});

  final NoteModel note;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AppCard(
      onTap: onTap,
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            height: 8,
            decoration: BoxDecoration(
              color: note.labelColor ?? AppColors.primary,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(AppDimensions.radiusLg)),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(AppDimensions.spacingLg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _NoteIndicators(note: note),
                      Text(
                        DateFormat.MMMd().format(note.updatedAt),
                        style: TextStyle(
                          fontSize: 10,
                          color: AppColors.textSecondary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppDimensions.spacingMd),
                  Text(
                    note.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.2,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Expanded(
                    child: Text(
                      note.content,
                      maxLines: 4,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppColors.textSecondary,
                            height: 1.4,
                            fontWeight: FontWeight.w500,
                          ),
                    ),
                  ),
                  if (note.tags.isNotEmpty) ...[
                    const SizedBox(height: AppDimensions.spacingMd),
                    _NoteTags(tags: note.tags),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NoteListTile extends StatelessWidget {
  const _NoteListTile({required this.note, required this.onTap});

  final NoteModel note;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final dateLabel = DateFormat.MMMd().format(note.updatedAt);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.only(bottom: AppDimensions.spacingMd),
      child: AppCard(
        onTap: onTap,
        padding: const EdgeInsets.all(AppDimensions.spacingLg),
        child: Row(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: (note.labelColor ?? AppColors.primary).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
              ),
              child: Icon(
                Icons.note_alt_rounded,
                color: note.labelColor ?? AppColors.primary,
                size: 24,
              ),
            ),
            const SizedBox(width: AppDimensions.spacingLg),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          note.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.2,
                              ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      _NoteIndicators(note: note, compact: true),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    note.content,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.textSecondary,
                          fontWeight: FontWeight.w500,
                        ),
                  ),
                  if (note.tags.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    _NoteTags(tags: note.tags),
                  ],
                ],
              ),
            ),
            const SizedBox(width: AppDimensions.spacingMd),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  dateLabel,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: 4),
                const Icon(Icons.arrow_forward_ios_rounded, size: 12, color: AppColors.textSecondary),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _NoteIndicators extends StatelessWidget {
  const _NoteIndicators({required this.note, this.compact = false});

  final NoteModel note;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final icons = <Widget>[];

    if (note.isPinned) {
      icons.add(Icon(
        Icons.push_pin_rounded,
        size: compact ? 12 : 14,
        color: AppColors.primary,
      ));
    }
    if (note.isFavorite) {
      if (icons.isNotEmpty) icons.add(const SizedBox(width: 4));
      icons.add(Icon(
        Icons.favorite_rounded,
        size: compact ? 12 : 14,
        color: AppColors.warning,
      ));
    }

    if (icons.isEmpty) return const SizedBox.shrink();

    return Row(mainAxisSize: MainAxisSize.min, children: icons);
  }
}

class _NoteTags extends StatelessWidget {
  const _NoteTags({required this.tags});

  final List<String> tags;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 6,
      runSpacing: 4,
      children: tags.take(2).map((tag) {
        return Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 8,
            vertical: 4,
          ),
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(AppDimensions.radiusFull),
          ),
          child: Text(
            '#$tag',
            style: const TextStyle(
              color: AppColors.primary,
              fontWeight: FontWeight.w800,
              fontSize: 10,
            ),
          ),
        );
      }).toList(),
    );
  }
}
