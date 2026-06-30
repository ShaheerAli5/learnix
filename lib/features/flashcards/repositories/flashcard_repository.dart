import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/api_client.dart';
import '../models/flashcard_model.dart';

class FlashcardRepository {
  FlashcardRepository(this._apiClient);
  final ApiClient _apiClient;

  Future<List<FlashcardModel>> getFlashcards() async {
    final response = await _apiClient.get<Map<String, dynamic>>('/flashcards');
    final data = response.data!['data'] as List;
    return data.map((e) => FlashcardModel.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<FlashcardModel> createFlashcard(FlashcardModel flashcard) async {
    final response = await _apiClient.post<Map<String, dynamic>>(
      '/flashcards',
      data: flashcard.toJson()..remove('id'),
    );
    return FlashcardModel.fromJson(response.data!['data'] as Map<String, dynamic>);
  }

  Future<FlashcardModel> updateFlashcard(FlashcardModel flashcard) async {
    final response = await _apiClient.put<Map<String, dynamic>>(
      '/flashcards/${flashcard.id}',
      data: flashcard.toJson(),
    );
    return FlashcardModel.fromJson(response.data!['data'] as Map<String, dynamic>);
  }

  Future<void> deleteFlashcard(String id) async {
    await _apiClient.delete<void>('/flashcards/$id');
  }

  Future<FlashcardModel> toggleFavorite(String id) async {
    final response = await _apiClient.put<Map<String, dynamic>>('/flashcards/$id/favorite');
    return FlashcardModel.fromJson(response.data!['data'] as Map<String, dynamic>);
  }

  Future<FlashcardModel> toggleMastered(String id) async {
    final response = await _apiClient.put<Map<String, dynamic>>('/flashcards/$id/mastered');
    return FlashcardModel.fromJson(response.data!['data'] as Map<String, dynamic>);
  }
}

final flashcardRepositoryProvider = Provider<FlashcardRepository>((ref) {
  return FlashcardRepository(ref.watch(apiClientProvider));
});
