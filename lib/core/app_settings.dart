import 'package:flutter/material.dart';
//import 'package:shared_preferences/shared_preferences.dart';

/// Device preference only; it contains no account or health information.
class AppSettings {
  AppSettings._();
  static final themeMode = ValueNotifier<ThemeMode>(ThemeMode.system);
  static const _themeKey = 'dawaa.theme_mode';

  static get SharedPreferences => null;

  static Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final stored = prefs.getString(_themeKey);
      themeMode.value = ThemeMode.values.firstWhere(
        (mode) => mode.name == stored, orElse: () => ThemeMode.system,
      );
    } catch (_) {
      themeMode.value = ThemeMode.system;
    }
  }

  static Future<void> setThemeMode(ThemeMode mode) async {
    final prefs = await SharedPreferences.getInstance();
    final saved = await prefs.setString(_themeKey, mode.name);
    if (!saved) throw StateError('Could not save the theme preference');
    themeMode.value = mode;
  }
}
