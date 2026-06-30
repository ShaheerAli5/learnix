import 'dart:convert';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/error_handler.dart';
import '../../../core/network/failures.dart';
import '../../../core/services/storage_service.dart';
import '../../../core/providers/storage_providers.dart';
import '../models/user_model.dart';

/// Authentication repository handling login, register, and session via Firebase.
class AuthRepository {
  AuthRepository(this._apiClient, this._storage)
      : _auth = FirebaseAuth.instance,
        _googleSignIn = GoogleSignIn();

  final ApiClient _apiClient;
  final StorageService _storage;
  final FirebaseAuth _auth;
  final GoogleSignIn _googleSignIn;

  Future<UserModel> login({
    required String email,
    required String password,
    bool rememberMe = false,
  }) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      final idToken = await credential.user?.getIdToken();
      
      final response = await _apiClient.post<Map<String, dynamic>>(
        '/auth/firebase-login',
        data: {'firebaseToken': idToken},
      );
      
      return _saveSession(response.data!['data'], rememberMe: rememberMe);
    } catch (e) {
      throw ErrorHandler.handle(e);
    }
  }

  Future<UserModel> googleSignIn() async {
    try {
      final googleUser = await _googleSignIn.signIn();
      if (googleUser == null) throw const UnknownFailure('Google Sign In cancelled');
      
      final googleAuth = await googleUser.authentication;
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );
      
      final userCredential = await _auth.signInWithCredential(credential);
      final idToken = await userCredential.user?.getIdToken();
      
      final response = await _apiClient.post<Map<String, dynamic>>(
        '/auth/firebase-login',
        data: {'firebaseToken': idToken},
      );
      
      return _saveSession(response.data!['data']);
    } catch (e) {
      throw ErrorHandler.handle(e);
    }
  }

  Future<UserModel> register({
    required String fullName,
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      await credential.user?.updateDisplayName(fullName);
      final idToken = await credential.user?.getIdToken();
      
      final response = await _apiClient.post<Map<String, dynamic>>(
        '/auth/firebase-login',
        data: {'firebaseToken': idToken},
      );
      
      return _saveSession(response.data!['data']);
    } catch (e) {
      throw ErrorHandler.handle(e);
    }
  }

  Future<void> sendPasswordReset(String email) async {
    try {
      await _apiClient.post<void>('/auth/forgot-password', data: {'email': email});
    } catch (_) {
      // Fallback to Firebase if backend endpoint fails
      await _auth.sendPasswordResetEmail(email: email);
    }
  }

  Future<void> verifyOtp(String email, String otp) async {
    await _apiClient.post<void>(
      '/auth/verify-otp',
      data: {'email': email, 'otp': otp},
    );
  }

  Future<void> resetPassword(String email, String password) async {
    await _apiClient.post<void>(
      '/auth/reset-password',
      data: {'email': email, 'password': password},
    );
  }

  Future<UserModel?> getCurrentUser() async {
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
    await _auth.signOut();
    await _googleSignIn.signOut();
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
    this.isInitialCheck = true,
    this.isAuthenticated = false,
    this.onboardingCompleted = false,
  });

  final UserModel? user;
  final bool isLoading;
  final bool isInitialCheck;
  final bool isAuthenticated;
  final bool onboardingCompleted;

  AuthState copyWith({
    UserModel? user,
    bool? isLoading,
    bool? isInitialCheck,
    bool? isAuthenticated,
    bool? onboardingCompleted,
  }) {
    return AuthState(
      user: user ?? this.user,
      isLoading: isLoading ?? this.isLoading,
      isInitialCheck: isInitialCheck ?? this.isInitialCheck,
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
    try {
      final onboarding = await _repository.isOnboardingCompleted();
      final user = await _repository.getCurrentUser();
      state = AuthState(
        user: user,
        isAuthenticated: user != null,
        onboardingCompleted: onboarding,
        isInitialCheck: false,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(isInitialCheck: false, isLoading: false);
    }
  }

  Future<void> login(String email, String password, {bool rememberMe = false}) async {
    try {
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
        isInitialCheck: false,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false);
      rethrow;
    }
  }

  Future<void> googleSignIn() async {
    try {
      state = state.copyWith(isLoading: true);
      final user = await _repository.googleSignIn();
      state = AuthState(
        user: user,
        isAuthenticated: true,
        onboardingCompleted: state.onboardingCompleted,
        isInitialCheck: false,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false);
      rethrow;
    }
  }

  Future<void> register(String fullName, String email, String password) async {
    try {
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
        isInitialCheck: false,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false);
      rethrow;
    }
  }

  Future<void> completeOnboarding() async {
    await _repository.completeOnboarding();
    state = state.copyWith(onboardingCompleted: true);
  }

  Future<void> logout() async {
    await _repository.logout();
    state = const AuthState(
      onboardingCompleted: true,
      isInitialCheck: false,
      isLoading: false,
    );
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier(ref.watch(authRepositoryProvider));
});
