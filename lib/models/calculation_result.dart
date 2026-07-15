class CalculationResult {
  final int years;
  final int months;
  final int days;
  final int weeks;
  final int hours;
  final int minutes;
  final int seconds;
  final DateTime nextBirthday;
  final String birthdayWeekday;
  final bool isLeapYear;
  final String zodiacSign;
  final String chineseZodiac;
  final String birthstone;
  final String birthFlower;
  final DateTime dateOfBirth;
  final DateTime targetDate;
  final String? name;
  final String? profileId;
  final DateTime createdAt;
  final String id;
  final bool isFavorite;

  CalculationResult({
    required this.years,
    required this.months,
    required this.days,
    required this.weeks,
    required this.hours,
    required this.minutes,
    required this.seconds,
    required this.nextBirthday,
    required this.birthdayWeekday,
    required this.isLeapYear,
    required this.zodiacSign,
    required this.chineseZodiac,
    required this.birthstone,
    required this.birthFlower,
    required this.dateOfBirth,
    required this.targetDate,
    this.name,
    this.profileId,
    DateTime? createdAt,
    String? id,
    this.isFavorite = false,
  })  : createdAt = createdAt ?? DateTime.now(),
        id = id ?? DateTime.now().millisecondsSinceEpoch.toString();

  Map<String, dynamic> toJson() => {
        'years': years,
        'months': months,
        'days': days,
        'weeks': weeks,
        'hours': hours,
        'minutes': minutes,
        'seconds': seconds,
        'nextBirthday': nextBirthday.toIso8601String(),
        'birthdayWeekday': birthdayWeekday,
        'isLeapYear': isLeapYear,
        'zodiacSign': zodiacSign,
        'chineseZodiac': chineseZodiac,
        'birthstone': birthstone,
        'birthFlower': birthFlower,
        'dateOfBirth': dateOfBirth.toIso8601String(),
        'targetDate': targetDate.toIso8601String(),
        'name': name,
        'profileId': profileId,
        'createdAt': createdAt.toIso8601String(),
        'id': id,
        'isFavorite': isFavorite,
      };

  factory CalculationResult.fromJson(Map<String, dynamic> json) =>
      CalculationResult(
        years: json['years'] as int,
        months: json['months'] as int,
        days: json['days'] as int,
        weeks: json['weeks'] as int,
        hours: json['hours'] as int,
        minutes: json['minutes'] as int,
        seconds: json['seconds'] as int,
        nextBirthday: DateTime.parse(json['nextBirthday'] as String),
        birthdayWeekday: json['birthdayWeekday'] as String,
        isLeapYear: json['isLeapYear'] as bool,
        zodiacSign: json['zodiacSign'] as String,
        chineseZodiac: json['chineseZodiac'] as String,
        birthstone: json['birthstone'] as String,
        birthFlower: json['birthFlower'] as String,
        dateOfBirth: DateTime.parse(json['dateOfBirth'] as String),
        targetDate: DateTime.parse(json['targetDate'] as String),
        name: json['name'] as String?,
        profileId: json['profileId'] as String?,
        createdAt: DateTime.parse(json['createdAt'] as String),
        id: json['id'] as String?,
        isFavorite: json['isFavorite'] as bool? ?? false,
      );

  CalculationResult copyWith({bool? isFavorite}) => CalculationResult(
        years: years,
        months: months,
        days: days,
        weeks: weeks,
        hours: hours,
        minutes: minutes,
        seconds: seconds,
        nextBirthday: nextBirthday,
        birthdayWeekday: birthdayWeekday,
        isLeapYear: isLeapYear,
        zodiacSign: zodiacSign,
        chineseZodiac: chineseZodiac,
        birthstone: birthstone,
        birthFlower: birthFlower,
        dateOfBirth: dateOfBirth,
        targetDate: targetDate,
        name: name,
        profileId: profileId,
        createdAt: createdAt,
        id: id,
        isFavorite: isFavorite ?? this.isFavorite,
      );
}