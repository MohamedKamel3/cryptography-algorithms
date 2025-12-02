import 'package:flutter/material.dart';

enum AppLanguage { en, ar }

class AppSettings {
  const AppSettings({
    this.language = AppLanguage.en,
    this.themeMode = ThemeMode.system,
  });

  final AppLanguage language;
  final ThemeMode themeMode;

  AppSettings copyWith({
    AppLanguage? language,
    ThemeMode? themeMode,
  }) {
    return AppSettings(
      language: language ?? this.language,
      themeMode: themeMode ?? this.themeMode,
    );
  }

  String get languageCode => language == AppLanguage.ar ? 'ar' : 'en';
}

