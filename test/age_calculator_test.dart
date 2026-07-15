import 'package:flutter_test/flutter_test.dart';
import 'package:smartage/utils/age_calculator.dart';

void main() {
  group('AgeCalculator.calculateAge', () {
    test('exact birthday', () {
      final result = AgeCalculator.calculateAge(
        DateTime(2000, 6, 15),
        DateTime(2025, 6, 15),
      );
      expect(result['years'], 25);
      expect(result['months'], 0);
      expect(result['days'], 0);
    });

    test('day before birthday', () {
      final result = AgeCalculator.calculateAge(
        DateTime(2000, 6, 15),
        DateTime(2025, 6, 14),
      );
      expect(result['years'], 24);
      expect(result['months'], 11);
      expect(result['days'], 30);
    });

    test('borrows days from the previous month correctly', () {
      // Jan 31 -> Mar 10: previous month of target is February (28 days
      // in 2025). Expected: 1 month, 10 days.
      final result = AgeCalculator.calculateAge(
        DateTime(2025, 1, 31),
        DateTime(2025, 3, 10),
      );
      expect(result['months'], 1);
      expect(result['days'], 10);
    });

    test('borrow across leap-year February', () {
      // Jan 31 -> Mar 1 in a leap year: Feb has 29 days.
      final result = AgeCalculator.calculateAge(
        DateTime(2024, 1, 31),
        DateTime(2024, 3, 1),
      );
      expect(result['months'], 1);
      expect(result['days'], 1);
    });

    test('birth date after target returns zeros', () {
      final result = AgeCalculator.calculateAge(
        DateTime(2030, 1, 1),
        DateTime(2025, 1, 1),
      );
      expect(result['years'], 0);
      expect(result['months'], 0);
      expect(result['days'], 0);
    });

    test('total days matches DateTime difference', () {
      final birth = DateTime(1990, 5, 20);
      final target = DateTime(2025, 5, 20);
      final result = AgeCalculator.calculateAge(birth, target);
      expect(result['totalDays'], target.difference(birth).inDays);
      expect(result['weeks'], target.difference(birth).inDays ~/ 7);
    });
  });

  group('AgeCalculator.getNextBirthday', () {
    test('is always in the future', () {
      final next = AgeCalculator.getNextBirthday(DateTime(1995, 8, 2));
      expect(next.isAfter(DateTime.now()), isTrue);
    });

    test('keeps month and day', () {
      final next = AgeCalculator.getNextBirthday(DateTime(1995, 8, 2));
      expect(next.month, 8);
      expect(next.day, 2);
    });
  });

  group('AgeCalculator.getZodiacSign', () {
    test('boundary dates', () {
      expect(AgeCalculator.getZodiacSign(DateTime(2000, 3, 21)), 'Aries');
      expect(AgeCalculator.getZodiacSign(DateTime(2000, 4, 19)), 'Aries');
      expect(AgeCalculator.getZodiacSign(DateTime(2000, 4, 20)), 'Taurus');
      expect(AgeCalculator.getZodiacSign(DateTime(2000, 12, 22)), 'Capricorn');
      expect(AgeCalculator.getZodiacSign(DateTime(2000, 1, 19)), 'Capricorn');
      expect(AgeCalculator.getZodiacSign(DateTime(2000, 2, 25)), 'Pisces');
    });
  });

  group('AgeCalculator.getChineseZodiac', () {
    test('known years', () {
      expect(AgeCalculator.getChineseZodiac(2016), 'Monkey');
      expect(AgeCalculator.getChineseZodiac(2024), 'Dragon');
      expect(AgeCalculator.getChineseZodiac(2000), 'Dragon');
    });
  });

  group('AgeCalculator.isLeapYear', () {
    test('classic rules', () {
      expect(AgeCalculator.isLeapYear(2024), isTrue);
      expect(AgeCalculator.isLeapYear(2000), isTrue);
      expect(AgeCalculator.isLeapYear(1900), isFalse);
      expect(AgeCalculator.isLeapYear(2025), isFalse);
    });
  });
}
