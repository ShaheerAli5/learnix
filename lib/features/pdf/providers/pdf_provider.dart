import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../repositories/pdf_repository.dart';

final pdfsProvider = FutureProvider<List<Map<String, dynamic>>>((ref) async {
  return ref.watch(pdfRepositoryProvider).getPdfs();
});

final pdfDetailProvider =
    FutureProvider.family<Map<String, dynamic>, String>((ref, id) async {
  return ref.watch(pdfRepositoryProvider).getPdfById(id);
});
