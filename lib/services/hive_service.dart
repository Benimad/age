import 'package:hive_flutter/hive_flutter.dart';
import 'package:smartage/core/constants.dart';
import 'dart:convert';

class HiveService {
  static Future<void> init() async {
    await Hive.initFlutter();
    await Hive.openBox(AppConstants.hiveBoxHistory);
    await Hive.openBox(AppConstants.hiveBoxProfiles);
    await Hive.openBox(AppConstants.hiveBoxFavorites);
    await Hive.openBox(AppConstants.hiveBoxSettings);
    await Hive.openBox(AppConstants.hiveBoxBackup);
  }

  // Generic CRUD operations
  static Box get _historyBox => Hive.box(AppConstants.hiveBoxHistory);
  static Box get _profilesBox => Hive.box(AppConstants.hiveBoxProfiles);
  static Box get _favoritesBox => Hive.box(AppConstants.hiveBoxFavorites);
  static Box get _settingsBox => Hive.box(AppConstants.hiveBoxSettings);

  // History
  static Future<void> saveHistory(String key, String value) async {
    await _historyBox.put(key, value);
  }

  static String? getHistory(String key) => _historyBox.get(key);

  static List<String> getAllHistory() =>
      _historyBox.values.cast<String>().toList();

  static Map<String, String> getAllHistoryWithKeys() {
    final map = <String, String>{};
    for (final key in _historyBox.keys) {
      map[key.toString()] = _historyBox.get(key).toString();
    }
    return map;
  }

  static Future<void> deleteHistory(String key) async {
    await _historyBox.delete(key);
  }

  static Future<void> clearHistory() async {
    await _historyBox.clear();
  }

  // Profiles
  static Future<void> saveProfile(String key, String value) async {
    await _profilesBox.put(key, value);
  }

  static String? getProfile(String key) => _profilesBox.get(key);

  static List<String> getAllProfiles() =>
      _profilesBox.values.cast<String>().toList();

  static Map<String, String> getAllProfilesWithKeys() {
    final map = <String, String>{};
    for (final key in _profilesBox.keys) {
      map[key.toString()] = _profilesBox.get(key).toString();
    }
    return map;
  }

  static Future<void> deleteProfile(String key) async {
    await _profilesBox.delete(key);
  }

  static Future<void> clearProfiles() async {
    await _profilesBox.clear();
  }

  // Favorites
  static Future<void> saveFavorite(String key, String value) async {
    await _favoritesBox.put(key, value);
  }

  static String? getFavorite(String key) => _favoritesBox.get(key);

  static List<String> getAllFavorites() =>
      _favoritesBox.values.cast<String>().toList();

  static Map<String, String> getAllFavoritesWithKeys() {
    final map = <String, String>{};
    for (final key in _favoritesBox.keys) {
      map[key.toString()] = _favoritesBox.get(key).toString();
    }
    return map;
  }

  static Future<void> deleteFavorite(String key) async {
    await _favoritesBox.delete(key);
  }

  static Future<void> clearFavorites() async {
    await _favoritesBox.clear();
  }

  // Settings
  static Future<void> saveSetting(String key, String value) async {
    await _settingsBox.put(key, value);
  }

  static String? getSetting(String key) => _settingsBox.get(key);

  static Map<String, String> getAllSettings() {
    final map = <String, String>{};
    for (final key in _settingsBox.keys) {
      map[key.toString()] = _settingsBox.get(key).toString();
    }
    return map;
  }

  // Backup
  static Future<String> createBackup() async {
    final backup = {
      'history': getAllHistoryWithKeys(),
      'profiles': getAllProfilesWithKeys(),
      'favorites': getAllFavoritesWithKeys(),
      'settings': getAllSettings(),
      'version': AppConstants.appVersion,
      'timestamp': DateTime.now().toIso8601String(),
    };
    return jsonEncode(backup);
  }

  static Future<bool> restoreBackup(String backupJson) async {
    try {
      final backup = jsonDecode(backupJson) as Map<String, dynamic>;
      if (backup['version'] == null) return false;

      // Clear existing data
      await clearHistory();
      await clearProfiles();
      await clearFavorites();

      // Restore history
      if (backup['history'] != null) {
        final history = backup['history'] as Map<String, dynamic>;
        for (final entry in history.entries) {
          await saveHistory(entry.key, entry.value.toString());
        }
      }

      // Restore profiles
      if (backup['profiles'] != null) {
        final profiles = backup['profiles'] as Map<String, dynamic>;
        for (final entry in profiles.entries) {
          await saveProfile(entry.key, entry.value.toString());
        }
      }

      // Restore favorites
      if (backup['favorites'] != null) {
        final favorites = backup['favorites'] as Map<String, dynamic>;
        for (final entry in favorites.entries) {
          await saveFavorite(entry.key, entry.value.toString());
        }
      }

      // Restore settings
      if (backup['settings'] != null) {
        final settings = backup['settings'] as Map<String, dynamic>;
        for (final entry in settings.entries) {
          await saveSetting(entry.key, entry.value.toString());
        }
      }

      return true;
    } catch (e) {
      return false;
    }
  }
}