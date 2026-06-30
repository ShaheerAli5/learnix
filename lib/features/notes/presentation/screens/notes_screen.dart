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
import '../../models/note_model.dart';
import '../../repositories/notes_repository.dart';

/// Notes library with grid/list views, search, and folder filters.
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

    return Scaffold(
      appBar: LearnixAppBar(
        title: l10n.notes,
        actions: [
          IconButton(
            tooltip: _isGridView ? l10n.listView : l10n.gridView,
            onPressed: () => setState(() => _isGridView = !_isGridView),
            icon: Icon(_isGridView ? Icons.view_list : Icons.grid_view),
          ),
        ],
      ),
      floatingActionButton: LearnixFab(
        onPressed: () => _openEditor(),
        label: l10n.createNote,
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
                    icon: Icons.note_alt_outlined,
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
    final l10n = AppLocalizations.of(context)!;
    final items = ['all', ...folders];

    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppDimensions.spacingLg),
        itemCount: items.length,
        separatorBuilder: (_, __) => const SizedBox(width: AppDimensions.spacingSm),
        itemBuilder: (context, index) {
          final value = items[index];
          final label = value == 'all' ? allLabel : value;
          final isSelected = selected == value;

          return FilterChip(
            label: Text(label),
            selected: isSelected,
            avatar: value == 'all'
                ? const Icon(Icons.folder_outlined, size: 18)
                : null,
            onSelected: (_) => onSelected(value),
            tooltip: l10n.folders,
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
      padding: const EdgeInsets.fromLTRB(
        AppDimensions.spacingLg,
        AppDimensions.spacingMd,
        AppDimensions.spacingLg,
        AppDimensions.spacing3xl + AppDimensions.fabSize,
      ),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: AppDimensions.spacingMd,
        mainAxisSpacing: AppDimensions.spacingMd,
        childAspectRatio: 0.85,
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
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(
        AppDimensions.spacingLg,
        AppDimensions.spacingMd,
        AppDimensions.spacingLg,
        AppDimensions.spacing3xl + AppDimensions.fabSize,
      ),
      itemCount: notes.length,
      separatorBuilder: (_, __) => const SizedBox(height: AppDimensions.spacingSm),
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
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (note.labelColor != null)
              Container(height: 6, color: note.labelColor),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(AppDimensions.spacingMd),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _NoteIndicators(note: note),
                    const SizedBox(height: AppDimensions.spacingSm),
                    Text(
                      note.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                    const SizedBox(height: AppDimensions.spacingXs),
                    Expanded(
                      child: Text(
                        note.content,
                        maxLines: 4,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: AppColors.textSecondary,
                            ),
                      ),
                    ),
                    if (note.tags.isNotEmpty) ...[
                      const SizedBox(height: AppDimensions.spacingSm),
                      _NoteTags(tags: note.tags),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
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

    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppDimensions.spacingLg,
          vertical: AppDimensions.spacingXs,
        ),
        leading: Container(
          width: 4,
          height: 48,
          decoration: BoxDecoration(
            color: note.labelColor ?? AppColors.primary,
            borderRadius: BorderRadius.circular(AppDimensions.radiusXs),
          ),
        ),
        title: Row(
          children: [
            Expanded(
              child: Text(
                note.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
            _NoteIndicators(note: note, compact: true),
          ],
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              note.content,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            if (note.tags.isNotEmpty) ...[
              const SizedBox(height: AppDimensions.spacingXs),
              _NoteTags(tags: note.tags),
            ],
          ],
        ),
        trailing: Text(
          dateLabel,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AppColors.textSecondary,
              ),
        ),
        onTap: onTap,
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
    final l10n = AppLocalizations.of(context)!;
    final icons = <Widget>[];

    if (note.isPinned) {
      icons.add(Tooltip(
        message: l10n.pinNote,
        child: Icon(
          Icons.push_pin,
          size: compact ? 14 : 16,
          color: AppColors.primary,
        ),
      ));
    }
    if (note.isFavorite) {
      if (icons.isNotEmpty) icons.add(const SizedBox(width: 4));
      icons.add(Tooltip(
        message: l10n.favorite,
        child: Icon(
          Icons.favorite,
          size: compact ? 14 : 16,
          color: AppColors.warning,
        ),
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
      spacing: AppDimensions.spacingXs,
      runSpacing: AppDimensions.spacingXs,
      children: tags.take(3).map((tag) {
        return Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimensions.spacingSm,
            vertical: 2,
          ),
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(AppDimensions.radiusXs),
          ),
          child: Text(
            tag,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: AppColors.primary,
                ),
          ),
        );
      }).toList(),
    );
  }
}
