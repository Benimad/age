import 'package:smartage/models/family_profile.dart';
import 'package:smartage/repositories/calculation_repository.dart';
import 'package:smartage/repositories/profile_repository.dart';

/// Seeds friendly sample data when the app is built with
/// `--dart-define=DEMO_MODE=true`. Used only to produce store screenshots;
/// it is compiled out of normal builds (the const is false, so the tree
/// shaker removes all of this).
class DemoData {
  static const bool enabled = bool.fromEnvironment('DEMO_MODE');

  static Future<void> seedIfEnabled() async {
    if (!enabled) return;

    final existing = await ProfileRepository.getProfiles();
    if (existing.isNotEmpty) return;

    final now = DateTime.now();

    // Family profiles with birthdays spread around today
    final profiles = [
      ('Sarah', DateTime(1995, now.month, now.day + 3 > 28 ? 2 : now.day + 3)),
      ('Liam', DateTime(2016, now.month + 1 > 12 ? 1 : now.month + 1, 9)),
      ('Mom', DateTime(1968, now.month, now.day + 12 > 28 ? 5 : now.day + 12)),
      ('Alex', DateTime(1990, now.month + 2 > 12 ? 2 : now.month + 2, 21)),
    ];
    for (final (name, birthday) in profiles) {
      await ProfileRepository.saveProfile(FamilyProfile(
        id: 'demo_$name',
        name: name,
        birthday: birthday,
        gender: 'Other',
      ));
    }

    // History + favorites
    final calcs = [
      ('Sarah', DateTime(1995, 8, 2)),
      ('Liam', DateTime(2016, 4, 9)),
      ('Grandpa', DateTime(1952, 11, 30)),
    ];
    for (final (name, dob) in calcs) {
      final result = CalculationRepository.calculate(
        dateOfBirth: dob,
        name: name,
      );
      await CalculationRepository.saveToHistory(result);
      if (name == 'Sarah') {
        await CalculationRepository.addToFavorites(result);
      }
    }
  }
}
