import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/api_client.dart';
import '../models/quiz_model.dart';

class QuizRepository {
  QuizRepository(this._apiClient);
  final ApiClient _apiClient;

  Future<List<QuizCategoryModel>> getCategories() async {
    final response = await _apiClient.get<Map<String, dynamic>>('/quiz/categories');
    final data = response.data!['data'] as List;
    return data.map((e) => QuizCategoryModel.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<List<QuizQuestionModel>> getQuestions(String categoryId) async {
    final response = await _apiClient.get<Map<String, dynamic>>('/quiz/$categoryId/questions');
    final data = response.data!['data'] as List;
    return data.map((e) => QuizQuestionModel.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<void> submitQuiz(String categoryId, int score, int total) async {
    await _apiClient.post<void>(
      '/quiz/submit',
      data: {'categoryId': categoryId, 'score': score, 'total': total},
    );
  }
}

final quizRepositoryProvider = Provider<QuizRepository>((ref) {
  return QuizRepository(ref.watch(apiClientProvider));
});
