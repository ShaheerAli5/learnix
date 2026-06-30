import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/api_client.dart';
import 'package:dio/dio.dart';

class ScannerRepository {
  ScannerRepository(this._apiClient);
  final ApiClient _apiClient;

  Future<String> performOcr(File image) async {
    final formData = FormData.fromMap({
      'file': await MultipartFile.fromFile(image.path),
    });

    final response = await _apiClient.post<Map<String, dynamic>>(
      '/ocr/process',
      data: formData,
    );
    
    return response.data!['data']['text'] as String;
  }
}

final scannerRepositoryProvider = Provider<ScannerRepository>((ref) {
  return ScannerRepository(ref.watch(apiClientProvider));
});
