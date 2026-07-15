import 'package:intl/intl.dart';

class AgeCalculator {
  /// Calculate age between two dates
  static Map<String, int> calculateAge(DateTime birthDate, DateTime targetDate) {
    if (birthDate.isAfter(targetDate)) {
      return {'years': 0, 'months': 0, 'days': 0, 'weeks': 0, 'hours': 0, 'minutes': 0, 'seconds': 0};
    }

    int years = targetDate.year - birthDate.year;
    int months = targetDate.month - birthDate.month;
    int days = targetDate.day - birthDate.day;

    if (days < 0) {
      months--;
      // Anchor at the birth day-of-month in the month before the target
      // (clamped to that month's length), then count remaining days.
      final prevMonthLastDay = DateTime(targetDate.year, targetDate.month, 0).day;
      final anchorDay =
          birthDate.day < prevMonthLastDay ? birthDate.day : prevMonthLastDay;
      final anchor =
          DateTime(targetDate.year, targetDate.month - 1, anchorDay);
      days = DateTime(targetDate.year, targetDate.month, targetDate.day)
          .difference(anchor)
          .inDays;
    }

    if (months < 0) {
      years--;
      months += 12;
    }

    final totalDays = targetDate.difference(birthDate).inDays;
    final weeks = totalDays ~/ 7;
    final hours = totalDays * 24 + targetDate.hour - birthDate.hour;
    final minutes = hours * 60 + targetDate.minute - birthDate.minute;
    final seconds = minutes * 60 + targetDate.second - birthDate.second;

    return {
      'years': years,
      'months': months,
      'days': days,
      'weeks': weeks,
      'hours': hours < 0 ? 0 : hours,
      'minutes': minutes < 0 ? 0 : minutes,
      'seconds': seconds < 0 ? 0 : seconds,
      'totalDays': totalDays,
    };
  }

  /// Calculate next birthday
  static DateTime getNextBirthday(DateTime birthDate) {
    final now = DateTime.now();
    final thisYearBirthday = DateTime(now.year, birthDate.month, birthDate.day);
    if (thisYearBirthday.isAfter(now)) {
      return thisYearBirthday;
    }
    return DateTime(now.year + 1, birthDate.month, birthDate.day);
  }

  /// Get birthday weekday name
  static String getBirthdayWeekday(DateTime date) {
    return DateFormat('EEEE').format(date);
  }

  /// Check if a year is leap year
  static bool isLeapYear(int year) {
    return (year % 4 == 0 && year % 100 != 0) || (year % 400 == 0);
  }

  /// Get zodiac sign
  static String getZodiacSign(DateTime date) {
    final month = date.month;
    final day = date.day;

    if ((month == 3 && day >= 21) || (month == 4 && day <= 19)) return 'Aries';
    if ((month == 4 && day >= 20) || (month == 5 && day <= 20)) return 'Taurus';
    if ((month == 5 && day >= 21) || (month == 6 && day <= 20)) return 'Gemini';
    if ((month == 6 && day >= 21) || (month == 7 && day <= 22)) return 'Cancer';
    if ((month == 7 && day >= 23) || (month == 8 && day <= 22)) return 'Leo';
    if ((month == 8 && day >= 23) || (month == 9 && day <= 22)) return 'Virgo';
    if ((month == 9 && day >= 23) || (month == 10 && day <= 22)) return 'Libra';
    if ((month == 10 && day >= 23) || (month == 11 && day <= 21)) return 'Scorpio';
    if ((month == 11 && day >= 22) || (month == 12 && day <= 21)) return 'Sagittarius';
    if ((month == 12 && day >= 22) || (month == 1 && day <= 19)) return 'Capricorn';
    if ((month == 1 && day >= 20) || (month == 2 && day <= 18)) return 'Aquarius';
    return 'Pisces';
  }

  /// Get Chinese zodiac
  static String getChineseZodiac(int year) {
    final animals = [
      'Monkey', 'Rooster', 'Dog', 'Pig', 'Rat', 'Ox',
      'Tiger', 'Rabbit', 'Dragon', 'Snake', 'Horse', 'Goat'
    ];
    return animals[year % 12];
  }

  /// Get birthstone
  static String getBirthstone(DateTime date) {
    final stones = {
      1: 'Garnet',
      2: 'Amethyst',
      3: 'Aquamarine',
      4: 'Diamond',
      5: 'Emerald',
      6: 'Pearl',
      7: 'Ruby',
      8: 'Peridot',
      9: 'Sapphire',
      10: 'Opal',
      11: 'Topaz',
      12: 'Turquoise',
    };
    return stones[date.month] ?? 'Garnet';
  }

  /// Get birth flower
  static String getBirthFlower(DateTime date) {
    final flowers = {
      1: 'Carnation',
      2: 'Violet',
      3: 'Daffodil',
      4: 'Daisy',
      5: 'Lily of the Valley',
      6: 'Rose',
      7: 'Larkspur',
      8: 'Gladiolus',
      9: 'Aster',
      10: 'Marigold',
      11: 'Chrysanthemum',
      12: 'Poinsettia',
    };
    return flowers[date.month] ?? 'Carnation';
  }

  /// Calculate days between two dates for countdown
  static int daysBetween(DateTime from, DateTime to) {
    from = DateTime(from.year, from.month, from.day);
    to = DateTime(to.year, to.month, to.day);
    return to.difference(from).inDays;
  }
}