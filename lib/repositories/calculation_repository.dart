import 'dart:convert';
import 'package:smartage/models/calculation_result.dart';
import 'package:smartage/services/hive_service.dart';
import 'package:smartage/utils/age_calculator.dart';

class CalculationRepository {
  /// Calculate age and return a CalculationResult
  static CalculationResult calculate({
    required DateTime dateOfBirth,
    DateTime? targetDate,
    String? name,
    String? profileId,
  }) {
    final target = targetDate ?? DateTime.now();
    final age = AgeCalculator.calculateAge(dateOfBirth, target);
    final nextBirthday = AgeCalculator.getNextBirthday(dateOfBirth);

    return CalculationResult(
      years: age['years']!,
      months: age['months']!,
      days: age['days']!,
      weeks: age['weeks']!,
      hours: age['hours']!,
      minutes: age['minutes']!,
      seconds: age['seconds']!,
      nextBirthday: nextBirthday,
      birthdayWeekday: AgeCalculator.getBirthdayWeekday(dateOfBirth),
      isLeapYear: AgeCalculator.isLeapYear(dateOfBirth.year),
      zodiacSign: AgeCalculator.getZodiacSign(dateOfBirth),
      chineseZodiac: AgeCalculator.getChineseZodiac(dateOfBirth.year),
      birthstone: AgeCalculator.getBirthstone(dateOfBirth),
      birthFlower: AgeCalculator.getBirthFlower(dateOfBirth),
      dateOfBirth: dateOfBirth,
      targetDate: target,
      name: name,
      profileId: profileId,
    );
  }

  /// Save calculation to history
  static Future<void> saveToHistory(CalculationResult result) async {
    await HiveService.saveHistory(result.id, jsonEncode(result.toJson()));
  }

  /// Get all history
  static Future<List<CalculationResult>> getHistory() async {
    final items = HiveService.getAllHistoryWithKeys();
    return items.entries
        .map((e) => CalculationResult.fromJson(
            jsonDecode(e.value) as Map<String, dynamic>))
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  /// Delete a history item
  static Future<void> deleteFromHistory(String id) async {
    await HiveService.deleteHistory(id);
  }

  /// Clear all history
  static Future<void> clearHistory() async {
    await HiveService.clearHistory();
  }

  /// Toggle favorite status
  static Future<void> toggleFavorite(CalculationResult result) async {
    final updated = result.copyWith(isFavorite: !result.isFavorite);
    await HiveService.saveHistory(result.id, jsonEncode(updated.toJson()));
    if (updated.isFavorite) {
      await HiveService.saveFavorite(result.id, jsonEncode(updated.toJson()));
    } else {
      await HiveService.deleteFavorite(result.id);
    }
  }

  /// Add to favorites
  static Future<void> addToFavorites(CalculationResult result) async {
    final updated = result.copyWith(isFavorite: true);
    await HiveService.saveHistory(result.id, jsonEncode(updated.toJson()));
    await HiveService.saveFavorite(result.id, jsonEncode(updated.toJson()));
  }

  /// Remove from favorites
  static Future<void> removeFromFavorites(String id) async {
    await HiveService.deleteFavorite(id);
  }

  /// Get all favorites
  static Future<List<CalculationResult>> getFavorites() async {
    final items = HiveService.getAllFavoritesWithKeys();
    return items.entries
        .map((e) => CalculationResult.fromJson(
            jsonDecode(e.value) as Map<String, dynamic>))
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }
}