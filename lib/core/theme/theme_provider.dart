import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../constants/app_constants.dart';
import '../providers/storage_providers.dart';
import '../services/storage_service.dart';

/// Theme mode preference: light, dark, or system.
enum AppThemeMode { light, dark, system }

/// Manages theme mode with persistence.
class ThemeModeNotifier extends StateNotifier<AppThemeMode> {
  ThemeModeNotifier(this._storage) : super(AppThemeMode.system) {
    _load();
  }

  final StorageService _storage;

  Future<void> _load() async {
    final value = _storage.getString(AppConstants.themeModeKey);
    if (value != null) {
      state = AppThemeMode.values.firstWhere(
        (e) => e.name == value,
        orElse: () => AppThemeMode.system,
      );
    }
  }

  Future<void> setThemeMode(AppThemeMode mode) async {
    state = mode;
    await _storage.setString(AppConstants.themeModeKey, mode.name);
  }

  ThemeMode get materialThemeMode => switch (state) {
        AppThemeMode.light => ThemeMode.light,
        AppThemeMode.dark => ThemeMode.dark,
        AppThemeMode.system => ThemeMode.system,
      };
}

final themeModeProvider =
    StateNotifierProvider<ThemeModeNotifier, AppThemeMode>((ref) {
  return ThemeModeNotifier(ref.watch(storageServiceProvider));
});
