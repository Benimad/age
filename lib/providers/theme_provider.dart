import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smartage/models/app_settings.dart';
import 'package:smartage/services/hive_service.dart';
import 'dart:convert';

class ThemeNotifier extends StateNotifier<AppSettings> {
  ThemeNotifier() : super(AppSettings()) {
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final data = HiveService.getSetting('app_settings');
    if (data != null) {
      state = AppSettings.fromJson(jsonDecode(data) as Map<String, dynamic>);
    }
  }

  Future<void> _saveSettings() async {
    await HiveService.saveSetting('app_settings', jsonEncode(state.toJson()));
  }

  void toggleTheme() {
    state = state.copyWith(isDarkMode: !state.isDarkMode);
    _saveSettings();
  }

  void setLanguage(String language) {
    state = state.copyWith(language: language);
    _saveSettings();
  }

  void setBirthdayReminders(bool value) {
    state = state.copyWith(birthdayReminders: value);
    _saveSettings();
  }

  void setRemind7DaysBefore(bool value) {
    state = state.copyWith(remind7DaysBefore: value);
    _saveSettings();
  }

  void setRemind1DayBefore(bool value) {
    state = state.copyWith(remind1DayBefore: value);
    _saveSettings();
  }

  void setRemindOnBirthday(bool value) {
    state = state.copyWith(remindOnBirthday: value);
    _saveSettings();
  }
}

final themeProvider = StateNotifierProvider<ThemeNotifier, AppSettings>((ref) {
  return ThemeNotifier();
});