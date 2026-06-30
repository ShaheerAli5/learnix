import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/failures.dart';
import '../../../core/services/storage_service.dart';
import '../../../core/providers/storage_providers.dart';
import '../models/user_model.dart';

/// Authentication repository handling login, register, and session.
class AuthRepository {
  AuthRepository(this._apiClient, this._storage);

  final ApiClient _apiClient;
  final StorageService _storage;

  Future<UserModel> login({
    required String email,
    required String password,
    bool rememberMe = false,
  }) async {
    try {
      final response = await _apiClient.post<Map<String, dynamic>>(
        '/auth/login',
        data: {'email': email, 'password': password},
      );
      return _saveSession(response.data!, rememberMe: rememberMe);
    } catch (_) {
      // Mock login for frontend development without backend
      final user = UserModel(
        id: 'demo-user',
        email: email,
        fullName: email.split('@').first,
        isPremium: false,
      );
      await _storage.setSecureString(AppConstants.tokenKey, 'demo-token');
      await _storage.setString(AppConstants.userKey, jsonEncode(user.toJson()));
      return user;
    }
  }

  Future<UserModel> register({
    required String fullName,
    required String email,
    required String password,
  }) async {
    try {
      final response = await _apiClient.post<Map<String, dynamic>>(
        '/auth/register',
        data: {
          'full_name': fullName,
          'email': email,
          'password': password,
        },
      );
      return _saveSession(response.data!);
    } catch (_) {
      final user = UserModel(
        id: 'demo-user',
        email: email,
        fullName: fullName,
      );
      await _storage.setSecureString(AppConstants.tokenKey, 'demo-token');
      await _storage.setString(AppConstants.userKey, jsonEncode(user.toJson()));
      return user;
    }
  }

  Future<void> sendPasswordReset(String email) async {
    try {
      await _apiClient.post<void>('/auth/forgot-password', data: {'email': email});
    } catch (_) {
      // Mock success for frontend
    }
  }

  Future<void> verifyOtp(String email, String otp) async {
    try {
      await _apiClient.post<void>(
        '/auth/verify-otp',
        data: {'email': email, 'otp': otp},
      );
    } catch (_) {
      if (otp.length != AppConstants.otpLength) {
        throw const ValidationFailure('Invalid OTP');
      }
    }
  }

  Future<void> resetPassword(String email, String password) async {
    try {
      await _apiClient.post<void>(
        '/auth/reset-password',
        data: {'email': email, 'password': password},
      );
    } catch (_) {
      // Mock success
    }
  }

  Future<UserModel?> getCurrentUser() async {
    final token = await _storage.getSecureString(AppConstants.tokenKey);
    if (token == null) return null;

    final userJson = _storage.getString(AppConstants.userKey);
    if (userJson != null) {
      return UserModel.fromJson(jsonDecode(userJson) as Map<String, dynamic>);
    }
    return null;
  }

  Future<bool> isOnboardingCompleted() async =>
      _storage.getBool(AppConstants.onboardingKey) ?? false;

  Future<void> completeOnboarding() =>
      _storage.setBool(AppConstants.onboardingKey, true);

  Future<void> logout() async {
    await _storage.deleteSecureString(AppConstants.tokenKey);
    await _storage.deleteSecureString(AppConstants.refreshTokenKey);
    await _storage.remove(AppConstants.userKey);
  }

  Future<UserModel> _saveSession(
    Map<String, dynamic> data, {
    bool rememberMe = false,
  }) async {
    final token = data['token'] as String?;
    final refresh = data['refresh_token'] as String?;
    final userMap = data['user'] as Map<String, dynamic>? ?? data;
    final user = UserModel.fromJson(userMap);

    if (token != null) {
      await _storage.setSecureString(AppConstants.tokenKey, token);
    }
    if (refresh != null && rememberMe) {
      await _storage.setSecureString(AppConstants.refreshTokenKey, refresh);
    }
    await _storage.setString(AppConstants.userKey, jsonEncode(user.toJson()));
    return user;
  }
}

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(
    ref.watch(apiClientProvider),
    ref.watch(storageServiceProvider),
  );
});

/// Auth state for the application.
class AuthState {
  const AuthState({
    this.user,
    this.isLoading = false,
    this.isAuthenticated = false,
    this.onboardingCompleted = false,
  });

  final UserModel? user;
  final bool isLoading;
  final bool isAuthenticated;
  final bool onboardingCompleted;

  AuthState copyWith({
    UserModel? user,
    bool? isLoading,
    bool? isAuthenticated,
    bool? onboardingCompleted,
  }) {
    return AuthState(
      user: user ?? this.user,
      isLoading: isLoading ?? this.isLoading,
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
    );
  }
}

/// Auth state notifier.
class AuthNotifier extends StateNotifier<AuthState> {
  AuthNotifier(this._repository) : super(const AuthState()) {
    checkAuthStatus();
  }

  final AuthRepository _repository;

  Future<void> checkAuthStatus() async {
    state = state.copyWith(isLoading: true);
    final onboarding = await _repository.isOnboardingCompleted();
    final user = await _repository.getCurrentUser();
    state = AuthState(
      user: user,
      isAuthenticated: user != null,
      onboardingCompleted: onboarding,
      isLoading: false,
    );
  }

  Future<void> login(String email, String password, {bool rememberMe = false}) async {
    state = state.copyWith(isLoading: true);
    final user = await _repository.login(
      email: email,
      password: password,
      rememberMe: rememberMe,
    );
    state = AuthState(
      user: user,
      isAuthenticated: true,
      onboardingCompleted: state.onboardingCompleted,
    );
  }

  Future<void> register(String fullName, String email, String password) async {
    state = state.copyWith(isLoading: true);
    final user = await _repository.register(
      fullName: fullName,
      email: email,
      password: password,
    );
    state = AuthState(
      user: user,
      isAuthenticated: true,
      onboardingCompleted: state.onboardingCompleted,
    );
  }

  Future<void> completeOnboarding() async {
    await _repository.completeOnboarding();
    state = state.copyWith(onboardingCompleted: true);
  }

  Future<void> logout() async {
    await _repository.logout();
    state = const AuthState(onboardingCompleted: true);
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier(ref.watch(authRepositoryProvider));
});
