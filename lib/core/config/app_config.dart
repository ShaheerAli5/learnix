import '../constants/app_constants.dart';

/// Runtime application configuration.
class AppConfig {
  const AppConfig({
    this.baseUrl = AppConstants.baseUrl,
    this.enableLogging = true,
  });

  final String baseUrl;
  final bool enableLogging;
}

