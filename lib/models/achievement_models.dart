class AchievementDto {
  final int id;
  final String name;
  final String? description;
  final String? icon;
  final int? xpRequirement;
  final int? streakRequirement;
  final int? studyHoursRequirement;
  final String? badgeColor;
  final bool isEarned;
  final DateTime? earnedAt;

  AchievementDto({
    required this.id,
    required this.name,
    this.description,
    this.icon,
    this.xpRequirement,
    this.streakRequirement,
    this.studyHoursRequirement,
    this.badgeColor,
    this.isEarned = false,
    this.earnedAt,
  });

  factory AchievementDto.fromJson(Map<String, dynamic> json) {
    return AchievementDto(
      id: json['id'],
      name: json['name'],
      description: json['description'],
      icon: json['icon'],
      xpRequirement: json['xpRequirement'],
      streakRequirement: json['streakRequirement'],
      studyHoursRequirement: json['studyHoursRequirement'],
      badgeColor: json['badgeColor'],
      isEarned: json['isEarned'] ?? false,
      earnedAt: json['earnedAt'] != null 
          ? DateTime.tryParse(json['earnedAt']) 
          : null,
    );
  }
}
