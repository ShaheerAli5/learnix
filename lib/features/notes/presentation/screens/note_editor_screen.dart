import 'package:flutter/material.dart';
import 'package:learnix/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/widgets/app_bar_widget.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/dialogs.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../core/widgets/shimmer_widgets.dart';
import '../../models/note_model.dart';
import '../../repositories/notes_repository.dart';

/// Create or edit a note with title, content, tags, and color label.
class NoteEditorScreen extends ConsumerStatefulWidget {
  const NoteEditorScreen({super.key, this.noteId});

  final String? noteId;

  @override
  ConsumerState<NoteEditorScreen> createState() => _NoteEditorScreenState();
}

class _NoteEditorScreenState extends ConsumerState<NoteEditorScreen> {
  final _titleController = TextEditingController();
  final _contentController = TextEditingController();
  final _tagsController = TextEditingController();

  Color? _selectedColor;
  bool _isPinned = false;
  bool _isFavorite = false;
  bool _isLoading = false;
  bool _isSaving = false;
  bool _isInitialized = false;

  bool get _isEditing => widget.noteId != null;

  @override
  void initState() {
    super.initState();
    if (_isEditing) {
      _loadNote();
    } else {
      _isInitialized = true;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    _tagsController.dispose();
    super.dispose();
  }

  Future<void> _loadNote() async {
    setState(() => _isLoading = true);
    try {
      final note = await ref.read(notesRepositoryProvider).getNote(widget.noteId!);
      if (!mounted) return;

      if (note == null) {
        AppSnackBar.show(context, AppLocalizations.of(context)!.somethingWentWrong, isError: true);
        context.pop();
        return;
      }

      _titleController.text = note.title;
      _contentController.text = note.content;
      _tagsController.text = note.tags.join(', ');
      _selectedColor = note.labelColor;
      _isPinned = note.isPinned;
      _isFavorite = note.isFavorite;
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _isInitialized = true;
        });
      }
    }
  }

  List<String> _parseTags(String raw) {
    return raw
        .split(',')
        .map((t) => t.trim())
        .where((t) => t.isNotEmpty)
        .toList();
  }

  Future<void> _save() async {
    if (_isSaving) return;

    final l10n = AppLocalizations.of(context)!;
    if (_titleController.text.trim().isEmpty) {
      AppSnackBar.show(context, l10n.emptyStateTitle, isError: true);
      return;
    }

    setState(() => _isSaving = true);

    try {
      final note = NoteModel(
        id: widget.noteId ?? const Uuid().v4(),
        title: _titleController.text.trim(),
        content: _contentController.text.trim(),
        updatedAt: DateTime.now(),
        tags: _parseTags(_tagsController.text),
        isPinned: _isPinned,
        isFavorite: _isFavorite,
        colorValue: _selectedColor?.toARGB32(),
      );

      await ref.read(notesRepositoryProvider).saveNote(note);
      ref.invalidate(notesProvider);

      if (!mounted) return;
      AppSnackBar.show(context, l10n.success);
      context.pop();
    } catch (_) {
      if (mounted) {
        AppSnackBar.show(context, l10n.somethingWentWrong, isError: true);
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    if (!_isInitialized) {
      return Scaffold(
        appBar: LearnixAppBar(
          title: _isEditing ? l10n.edit : l10n.createNote,
          showBack: true,
        ),
        body: _isLoading ? const SkeletonLoader(itemCount: 3) : const SizedBox.shrink(),
      );
    }

    return Scaffold(
      appBar: LearnixAppBar(
        title: _isEditing ? l10n.edit : l10n.createNote,
        showBack: true,
        actions: [
          IconButton(
            tooltip: l10n.pinNote,
            onPressed: () => setState(() => _isPinned = !_isPinned),
            icon: Icon(
              _isPinned ? Icons.push_pin : Icons.push_pin_outlined,
              color: _isPinned ? AppColors.primary : null,
            ),
          ),
          IconButton(
            tooltip: l10n.favorite,
            onPressed: () => setState(() => _isFavorite = !_isFavorite),
            icon: Icon(
              _isFavorite ? Icons.favorite : Icons.favorite_border,
              color: _isFavorite ? AppColors.warning : null,
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppDimensions.spacingLg),
        children: [
            AppTextField(
              controller: _titleController,
              hint: l10n.notes,
              label: l10n.notes,
            ),
            const SizedBox(height: AppDimensions.spacingLg),
            AppTextField(
              controller: _contentController,
              hint: l10n.emptyStateSubtitle,
              maxLines: 12,
            ),
            const SizedBox(height: AppDimensions.spacingLg),
            AppTextField(
              controller: _tagsController,
              hint: 'physics, exam, biology',
              label: l10n.tags,
            ),
            const SizedBox(height: AppDimensions.spacingLg),
            _ColorPicker(
              selected: _selectedColor,
              onSelected: (color) => setState(() => _selectedColor = color),
            ),
            const SizedBox(height: AppDimensions.spacingXxl),
            PrimaryButton(
              label: l10n.save,
              isLoading: _isSaving,
              onPressed: _save,
              icon: Icons.save_outlined,
            ),
          ],
        ),
    );
  }
}

class _ColorPicker extends StatelessWidget {
  const _ColorPicker({
    required this.selected,
    required this.onSelected,
  });

  final Color? selected;
  final ValueChanged<Color?> onSelected;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppDimensions.spacingMd,
      runSpacing: AppDimensions.spacingMd,
      children: [
        _ColorSwatch(
          color: null,
          isSelected: selected == null,
          onTap: () => onSelected(null),
        ),
        ...AppColors.noteLabelColors.map((color) {
          return _ColorSwatch(
            color: color,
            isSelected: selected == color,
            onTap: () => onSelected(color),
          );
        }),
      ],
    );
  }
}

class _ColorSwatch extends StatelessWidget {
  const _ColorSwatch({
    required this.color,
    required this.isSelected,
    required this.onTap,
  });

  final Color? color;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: color ?? Theme.of(context).cardTheme.color,
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.divider,
            width: isSelected ? 3 : 1,
          ),
        ),
        child: color == null
            ? Icon(Icons.block, size: 18, color: AppColors.textSecondary)
            : isSelected
                ? const Icon(Icons.check, size: 18, color: Colors.white)
                : null,
      ),
    );
  }
}
