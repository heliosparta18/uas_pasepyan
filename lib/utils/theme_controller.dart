import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeController extends ValueNotifier<ThemeMode> {
  static const String _themeKey = 'theme_mode';

  ThemeController([super.initialMode = ThemeMode.dark]);

  Future<void> loadSavedTheme() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getString(_themeKey);
      if (saved == ThemeMode.light.name) {
        super.value = ThemeMode.light;
      } else if (saved == ThemeMode.dark.name) {
        super.value = ThemeMode.dark;
      }
    } catch (_) {
      // Fallback ke tema default jika penyimpanan lokal belum siap.
    }
  }

  @override
  set value(ThemeMode newValue) {
    if (super.value == newValue) return;
    super.value = newValue;
    _persistTheme(newValue);
  }

  Future<void> _persistTheme(ThemeMode mode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_themeKey, mode.name);
  }
}