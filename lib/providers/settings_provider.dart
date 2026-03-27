import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _kThemeMode = 'pref_theme_mode';
const _kFontScale = 'pref_font_scale';
const _kNotificationsEnabled = 'pref_notifications_enabled';
const _kLanguage = 'pref_language';

class AppSettings {
  final ThemeMode themeMode;
  final double fontScale;
  final bool notificationsEnabled;
  final String language;

  const AppSettings({
    this.themeMode = ThemeMode.system,
    this.fontScale = 1.0,
    this.notificationsEnabled = true,
    this.language = 'en',
  });

  AppSettings copyWith({
    ThemeMode? themeMode,
    double? fontScale,
    bool? notificationsEnabled,
    String? language,
  }) {
    return AppSettings(
      themeMode: themeMode ?? this.themeMode,
      fontScale: fontScale ?? this.fontScale,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      language: language ?? this.language,
    );
  }
}

class SettingsNotifier extends Notifier<AppSettings> {
  @override
  AppSettings build() {
    _loadFromPrefs();
    return const AppSettings();
  }

  Future<void> _loadFromPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    final themeName = prefs.getString(_kThemeMode) ?? 'system';
    final fontScale = prefs.getDouble(_kFontScale) ?? 1.0;
    final notifEnabled = prefs.getBool(_kNotificationsEnabled) ?? true;
    final language = prefs.getString(_kLanguage) ?? 'en';

    state = AppSettings(
      themeMode: _themeModeFromString(themeName),
      fontScale: fontScale,
      notificationsEnabled: notifEnabled,
      language: language,
    );
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    state = state.copyWith(themeMode: mode);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kThemeMode, mode.name);
  }

  Future<void> setFontScale(double scale) async {
    state = state.copyWith(fontScale: scale);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_kFontScale, scale);
  }

  Future<void> setNotificationsEnabled(bool enabled) async {
    state = state.copyWith(notificationsEnabled: enabled);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kNotificationsEnabled, enabled);
  }

  Future<void> setLanguage(String lang) async {
    state = state.copyWith(language: lang);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kLanguage, lang);
  }

  static ThemeMode _themeModeFromString(String name) {
    switch (name) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }
}

final settingsProvider =
    NotifierProvider<SettingsNotifier, AppSettings>(SettingsNotifier.new);
