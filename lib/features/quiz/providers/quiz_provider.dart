import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/quiz_model.dart';
import '../repositories/quiz_repository.dart';

final quizCategoriesProvider = FutureProvider<List<QuizCategoryModel>>((ref) async {
  return ref.watch(quizRepositoryProvider).getCategories();
});

final quizQuestionsProvider =
    FutureProvider.family<List<QuizQuestionModel>, String>((ref, categoryId) async {
  return ref.watch(quizRepositoryProvider).getQuestions(categoryId);
});
