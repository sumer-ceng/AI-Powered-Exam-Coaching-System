class StudyStreakDto {
  final int id;
  final int userId;
  final String startDate;
  final String? endDate;
  final int currentDays;
  final bool isActive;

  StudyStreakDto({
    required this.id,
    required this.userId,
    required this.startDate,
    this.endDate,
    required this.currentDays,
    required this.isActive,
  });

  factory StudyStreakDto.fromJson(Map<String, dynamic> json) {
    return StudyStreakDto(
      id: json['id'],
      userId: json['userId'],
      startDate: json['startDate'],
      endDate: json['endDate'],
      currentDays: json['currentDays'],
      isActive: json['isActive'],
    );
  }
}

class CurrentStreakStatusDto {
  final int currentStreak;
  final int longestStreak;
  final bool hasStudiedToday;
  final List<StudyStreakDto> streakHistory;

  CurrentStreakStatusDto({
    required this.currentStreak,
    required this.longestStreak,
    required this.hasStudiedToday,
    required this.streakHistory,
  });

  factory CurrentStreakStatusDto.fromJson(Map<String, dynamic> json) {
    return CurrentStreakStatusDto(
      currentStreak: json['currentStreak'],
      longestStreak: json['longestStreak'] ?? 0,
      hasStudiedToday: json['hasStudiedToday'] ?? false,
      streakHistory: (json['streakHistory'] as List?)
          ?.map((e) => StudyStreakDto.fromJson(e))
          .toList() ?? [],
    );
  }
}
