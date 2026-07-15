class AppSettings {
  final bool isDarkMode;
  final String language;
  final bool birthdayReminders;
  final bool remind7DaysBefore;
  final bool remind1DayBefore;
  final bool remindOnBirthday;

  AppSettings({
    this.isDarkMode = false,
    this.language = 'en',
    this.birthdayReminders = true,
    this.remind7DaysBefore = true,
    this.remind1DayBefore = true,
    this.remindOnBirthday = true,
  });

  Map<String, dynamic> toJson() => {
        'isDarkMode': isDarkMode,
        'language': language,
        'birthdayReminders': birthdayReminders,
        'remind7DaysBefore': remind7DaysBefore,
        'remind1DayBefore': remind1DayBefore,
        'remindOnBirthday': remindOnBirthday,
      };

  factory AppSettings.fromJson(Map<String, dynamic> json) => AppSettings(
        isDarkMode: json['isDarkMode'] as bool? ?? false,
        language: json['language'] as String? ?? 'en',
        birthdayReminders: json['birthdayReminders'] as bool? ?? true,
        remind7DaysBefore: json['remind7DaysBefore'] as bool? ?? true,
        remind1DayBefore: json['remind1DayBefore'] as bool? ?? true,
        remindOnBirthday: json['remindOnBirthday'] as bool? ?? true,
      );

  AppSettings copyWith({
    bool? isDarkMode,
    String? language,
    bool? birthdayReminders,
    bool? remind7DaysBefore,
    bool? remind1DayBefore,
    bool? remindOnBirthday,
  }) =>
      AppSettings(
        isDarkMode: isDarkMode ?? this.isDarkMode,
        language: language ?? this.language,
        birthdayReminders: birthdayReminders ?? this.birthdayReminders,
        remind7DaysBefore: remind7DaysBefore ?? this.remind7DaysBefore,
        remind1DayBefore: remind1DayBefore ?? this.remind1DayBefore,
        remindOnBirthday: remindOnBirthday ?? this.remindOnBirthday,
      );
}