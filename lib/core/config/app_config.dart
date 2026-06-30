import '../constants/app_constants.dart';

/// Runtime application configuration.
class AppConfig {
  const AppConfig({
    this.baseUrl = AppConstants.baseUrl,
    this.enableLogging = true,
    this.mockApi = true,
  });

  final String baseUrl;
  final bool enableLogging;
  final bool mockApi;
}
