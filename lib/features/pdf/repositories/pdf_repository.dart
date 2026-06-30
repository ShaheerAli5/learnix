import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/api_client.dart';

class PdfRepository {
  PdfRepository(this._apiClient);
  final ApiClient _apiClient;

  Future<List<Map<String, dynamic>>> getPdfs() async {
    final response = await _apiClient.get<Map<String, dynamic>>('/pdf');
    return (response.data!['data'] as List).cast<Map<String, dynamic>>();
  }

  Future<Map<String, dynamic>> uploadPdf(File file) async {
    final formData = FormData.fromMap({
      'pdf': await MultipartFile.fromFile(file.path, filename: file.path.split('/').last),
    });
    final response = await _apiClient.post<Map<String, dynamic>>('/pdf/upload', data: formData);
    return response.data!['data'] as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> getPdfById(String id) async {
    final response = await _apiClient.get<Map<String, dynamic>>('/pdf/$id');
    return response.data!['data'] as Map<String, dynamic>;
  }

  Future<void> deletePdf(String id) async {

    await _apiClient.delete<void>('/pdf/$id');
  }

  Future<String> getSummary(String id) async {
    final response = await _apiClient.post<Map<String, dynamic>>('/pdf/summary', data: {'id': id});
    return response.data!['data']['summary'] as String;
  }

  Future<String> chatWithPdf(String id, String message) async {
    final response = await _apiClient.post<Map<String, dynamic>>(
      '/pdf/chat', 
      data: {'id': id, 'message': message}
    );
    return response.data!['data']['answer'] as String;
  }
}

final pdfRepositoryProvider = Provider<PdfRepository>((ref) {
  return PdfRepository(ref.watch(apiClientProvider));
});
