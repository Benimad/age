import 'dart:convert';
import 'package:smartage/models/family_profile.dart';
import 'package:smartage/services/hive_service.dart';

class ProfileRepository {
  /// Save a profile
  static Future<void> saveProfile(FamilyProfile profile) async {
    await HiveService.saveProfile(profile.id, jsonEncode(profile.toJson()));
  }

  /// Get all profiles
  static Future<List<FamilyProfile>> getProfiles() async {
    final items = HiveService.getAllProfilesWithKeys();
    return items.entries
        .map((e) => FamilyProfile.fromJson(
            jsonDecode(e.value) as Map<String, dynamic>))
        .toList()
      ..sort((a, b) => a.name.compareTo(b.name));
  }

  /// Delete a profile
  static Future<void> deleteProfile(String id) async {
    await HiveService.deleteProfile(id);
  }

  /// Get a single profile
  static Future<FamilyProfile?> getProfile(String id) async {
    final data = HiveService.getProfile(id);
    if (data == null) return null;
    return FamilyProfile.fromJson(jsonDecode(data) as Map<String, dynamic>);
  }
}