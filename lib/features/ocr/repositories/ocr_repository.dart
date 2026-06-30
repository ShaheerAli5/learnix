import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/api_client.dart';

class OcrRepository {
  OcrRepository(this._apiClient);
  final ApiClient _apiClient;

  Future<String> uploadAndOcr(File image) async {
    final formData = FormData.fromMap({
      'image': await MultipartFile.fromFile(image.path),
    });
    final response = await _apiClient.post<Map<String, dynamic>>('/scanner/upload', data: formData);
    final imageUrl = response.data!['data']['url'] as String;
    
    final ocrResponse = await _apiClient.post<Map<String, dynamic>>('/scanner/ocr', data: {'imageUrl': imageUrl});
    return ocrResponse.data!['data']['text'] as String;
  }

  Future<String> summarize(String text) async {
    final response = await _apiClient.post<Map<String, dynamic>>('/scanner/summarize', data: {'text': text});
    return response.data!['data']['summary'] as String;
  }

  Future<String> translate(String text, String targetLanguage) async {
    final response = await _apiClient.post<Map<String, dynamic>>(
      '/scanner/translate', 
      data: {'text': text, 'targetLanguage': targetLanguage}
    );
    return response.data!['data']['translation'] as String;
  }
}

final ocrRepositoryProvider = Provider<OcrRepository>((ref) {
  return OcrRepository(ref.watch(apiClientProvider));
});
