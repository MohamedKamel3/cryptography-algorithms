import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/app_settings.dart';

final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('SharedPreferences not initialized');
});

final settingsControllerProvider =
    StateNotifierProvider<SettingsController, AppSettings>((ref) {
      final prefs = ref.watch(sharedPreferencesProvider);
      return SettingsController(prefs);
    });

class SettingsController extends StateNotifier<AppSettings> {
  SettingsController(this._prefs) : super(const AppSettings()) {
    _load();
  }

  final SharedPreferences _prefs;

  static const _languageKey = 'settings_language';
  static const _themeKey = 'settings_theme';

  Future<void> _load() async {
    final languageIndex = _prefs.getInt(_languageKey);
    final themeIndex = _prefs.getInt(_themeKey);
    state = state.copyWith(
      language: languageIndex != null
          ? AppLanguage.values[languageIndex]
          : state.language,
      themeMode: themeIndex != null
          ? ThemeMode.values[themeIndex]
          : state.themeMode,
    );
  }

  Future<void> setLanguage(AppLanguage language) async {
    state = state.copyWith(language: language);
    await _prefs.setInt(_languageKey, language.index);
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    state = state.copyWith(themeMode: mode);
    await _prefs.setInt(_themeKey, mode.index);
  }
}
