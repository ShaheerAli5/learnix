import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../models/note_model.dart';

/// Notes repository using Learnix API.
class NotesRepository {
  NotesRepository(this._apiClient);

  final ApiClient _apiClient;

  Future<List<NoteModel>> getNotes() async {
    final response = await _apiClient.get<Map<String, dynamic>>('/notes');
    final data = response.data!['data'] as List;
    return data.map((e) => NoteModel.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<NoteModel?> getNote(String id) async {
    final response = await _apiClient.get<Map<String, dynamic>>('/notes/$id');
    return NoteModel.fromJson(response.data!['data'] as Map<String, dynamic>);
  }

  Future<NoteModel> saveNote(NoteModel note) async {
    if (note.id.startsWith('new_') || note.id.isEmpty) {
      final response = await _apiClient.post<Map<String, dynamic>>(
        '/notes',
        data: note.toJson()..remove('id'),
      );
      return NoteModel.fromJson(response.data!['data'] as Map<String, dynamic>);
    } else {
      final response = await _apiClient.put<Map<String, dynamic>>(
        '/notes/${note.id}',
        data: note.toJson(),
      );
      return NoteModel.fromJson(response.data!['data'] as Map<String, dynamic>);
    }
  }

  Future<void> deleteNote(String id) async {
    await _apiClient.delete<void>('/notes/$id');
  }

  Future<NoteModel> toggleFavorite(String id) async {
    final response = await _apiClient.put<Map<String, dynamic>>('/notes/$id/favorite');
    return NoteModel.fromJson(response.data!['data'] as Map<String, dynamic>);
  }

  Future<NoteModel> togglePin(String id) async {
    final response = await _apiClient.put<Map<String, dynamic>>('/notes/$id/pin');
    return NoteModel.fromJson(response.data!['data'] as Map<String, dynamic>);
  }
}

final notesRepositoryProvider = Provider<NotesRepository>((ref) {
  return NotesRepository(ref.watch(apiClientProvider));
});

final notesProvider = FutureProvider<List<NoteModel>>((ref) async {
  return ref.watch(notesRepositoryProvider).getNotes();
});
