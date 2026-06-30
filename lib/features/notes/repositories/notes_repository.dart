import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_colors.dart';
import '../models/note_model.dart';

/// Notes repository with mock offline-capable data.
class NotesRepository {
  final List<NoteModel> _notes = [
    NoteModel(
      id: '1',
      title: 'Physics Formulas',
      content: 'F = ma\nE = mc²',
      updatedAt: DateTime.now().subtract(const Duration(hours: 3)),
      isPinned: true,
      tags: ['physics', 'exam'],
      colorValue: AppColors.primary.toARGB32(),
    ),
    NoteModel(
      id: '2',
      title: 'Biology Notes',
      content: 'Cell structure and function...',
      updatedAt: DateTime.now().subtract(const Duration(days: 2)),
      isFavorite: true,
      tags: ['biology'],
      colorValue: AppColors.accent.toARGB32(),
    ),
  ];

  Future<List<NoteModel>> getNotes() async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    return List.from(_notes)
      ..sort((a, b) {
        if (a.isPinned != b.isPinned) return a.isPinned ? -1 : 1;
        return b.updatedAt.compareTo(a.updatedAt);
      });
  }

  Future<NoteModel?> getNote(String id) async {
    await Future<void>.delayed(const Duration(milliseconds: 100));
    try {
      return _notes.firstWhere((n) => n.id == id);
    } catch (_) {
      return null;
    }
  }

  Future<NoteModel> saveNote(NoteModel note) async {
    final index = _notes.indexWhere((n) => n.id == note.id);
    if (index >= 0) {
      _notes[index] = note.copyWith(updatedAt: DateTime.now());
      return _notes[index];
    }
    _notes.insert(0, note.copyWith(updatedAt: DateTime.now()));
    return _notes.first;
  }

  Future<void> deleteNote(String id) async {
    _notes.removeWhere((n) => n.id == id);
  }
}

final notesRepositoryProvider = Provider<NotesRepository>((ref) => NotesRepository());

final notesProvider = FutureProvider<List<NoteModel>>((ref) async {
  return ref.watch(notesRepositoryProvider).getNotes();
});
