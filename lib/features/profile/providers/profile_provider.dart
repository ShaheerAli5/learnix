import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../repositories/profile_repository.dart';

final profileStatsProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  return ref.watch(profileRepositoryProvider).getStatistics();
});
