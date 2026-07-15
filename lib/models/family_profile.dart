class FamilyProfile {
  final String id;
  final String name;
  final DateTime birthday;
  final String gender;
  final String? photoPath;
  final String? notes;
  final DateTime createdAt;

  FamilyProfile({
    required this.id,
    required this.name,
    required this.birthday,
    required this.gender,
    this.photoPath,
    this.notes,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'birthday': birthday.toIso8601String(),
        'gender': gender,
        'photoPath': photoPath,
        'notes': notes,
        'createdAt': createdAt.toIso8601String(),
      };

  factory FamilyProfile.fromJson(Map<String, dynamic> json) => FamilyProfile(
        id: json['id'] as String,
        name: json['name'] as String,
        birthday: DateTime.parse(json['birthday'] as String),
        gender: json['gender'] as String,
        photoPath: json['photoPath'] as String?,
        notes: json['notes'] as String?,
        createdAt: DateTime.parse(json['createdAt'] as String),
      );
}