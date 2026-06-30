import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/api_client.dart';
import '../../authentication/models/user_model.dart';

class ProfileRepository {
  ProfileRepository(this._apiClient);
  final ApiClient _apiClient;

  Future<UserModel> getProfile() async {
    final response = await _apiClient.get<Map<String, dynamic>>('/profile');
    return UserModel.fromJson(response.data!['data'] as Map<String, dynamic>);
  }

  Future<UserModel> updateProfile(Map<String, dynamic> data) async {
    final response = await _apiClient.put<Map<String, dynamic>>('/profile', data: data);
    return UserModel.fromJson(response.data!['data'] as Map<String, dynamic>);
  }

  Future<Map<String, dynamic>> getStatistics() async {
    final response = await _apiClient.get<Map<String, dynamic>>('/statistics');
    return response.data!['data'] as Map<String, dynamic>;
  }
}

final profileRepositoryProvider = Provider<ProfileRepository>((ref) {
  return ProfileRepository(ref.watch(apiClientProvider));
});
