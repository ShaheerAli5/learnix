import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/flashcard_model.dart';
import '../repositories/flashcard_repository.dart';

final flashcardsProvider = FutureProvider<List<FlashcardModel>>((ref) async {
  final repository = ref.watch(flashcardRepositoryProvider);
  return repository.getFlashcards();
});
