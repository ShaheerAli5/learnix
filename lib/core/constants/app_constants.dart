/// Application-wide constants.
abstract final class AppConstants {
  static const String appName = 'Learnix';
  static const String appTagline = 'Learn Smarter with AI';
  static const String packageName = 'com.learnix.app';

  static const String baseUrl = 'https://api.learnix.com/api/v1';
  static const Duration connectTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);
  static const Duration splashDuration = Duration(seconds: 2);

  static const String tokenKey = 'auth_token';
  static const String refreshTokenKey = 'refresh_token';
  static const String userKey = 'user_data';
  static const String onboardingKey = 'onboarding_completed';
  static const String themeModeKey = 'theme_mode';
  static const String localeKey = 'locale';

  static const int paginationLimit = 20;
  static const int otpLength = 6;
  static const int pomodoroFocusMinutes = 25;
  static const int pomodoroBreakMinutes = 5;
}
