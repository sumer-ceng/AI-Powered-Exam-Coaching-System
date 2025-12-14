/// Backend StartPomodoroRequest için DTO
class StartPomodoroRequest {
  final int? subjectId;
  final int? scheduleId;
  final int plannedDurationMinutes;
  final String sessionType; // STUDY, SHORT_BREAK, LONG_BREAK
  final String? notes;

  StartPomodoroRequest({
    this.subjectId,
    this.scheduleId,
    this.plannedDurationMinutes = 25,
    this.sessionType = 'STUDY',
    this.notes,
  });

  Map<String, dynamic> toJson() => {
        if (subjectId != null) 'subjectId': subjectId,
        if (scheduleId != null) 'scheduleId': scheduleId,
        'plannedDurationMinutes': plannedDurationMinutes,
        'sessionType': sessionType,
        if (notes != null) 'notes': notes,
      };
}

/// Backend CompletePomodoroRequest için DTO
class CompletePomodoroRequest {
  final int? actualDurationMinutes;
  final String? notes;

  CompletePomodoroRequest({
    this.actualDurationMinutes,
    this.notes,
  });

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    if (actualDurationMinutes != null) {
      map['actualDurationMinutes'] = actualDurationMinutes;
    }
    if (notes != null) map['notes'] = notes;
    return map;
  }
}

/// Backend PomodoroSessionDto için model
class PomodoroSessionDto {
  final int id;
  final int userId;
  final int? subjectId;
  final String? subjectName;
  final int? scheduleId;
  final String sessionType;
  final int plannedDurationMinutes;
  final int? actualDurationMinutes;
  final DateTime startTime;
  final DateTime? endTime;
  final bool isCompleted;
  final String? notes;
  final int xpEarned;
  final DateTime createdAt;

  PomodoroSessionDto({
    required this.id,
    required this.userId,
    this.subjectId,
    this.subjectName,
    this.scheduleId,
    required this.sessionType,
    required this.plannedDurationMinutes,
    this.actualDurationMinutes,
    required this.startTime,
    this.endTime,
    required this.isCompleted,
    this.notes,
    required this.xpEarned,
    required this.createdAt,
  });

  factory PomodoroSessionDto.fromJson(Map<String, dynamic> json) {
    return PomodoroSessionDto(
      id: json['id'] ?? 0,
      userId: json['userId'] ?? 0,
      subjectId: json['subjectId'],
      subjectName: json['subjectName'],
      scheduleId: json['scheduleId'],
      sessionType: json['sessionType'] ?? 'STUDY',
      plannedDurationMinutes: json['plannedDurationMinutes'] ?? 25,
      actualDurationMinutes: json['actualDurationMinutes'],
      startTime: DateTime.parse(json['startTime']),
      endTime: json['endTime'] != null ? DateTime.parse(json['endTime']) : null,
      isCompleted: json['isCompleted'] ?? false,
      notes: json['notes'],
      xpEarned: json['xpEarned'] ?? 0,
      createdAt: DateTime.parse(json['createdAt']),
    );
  }
}

/// Backend PomodoroStatsDto için model
class PomodoroStatsDto {
  final int totalSessions;
  final int completedSessions;
  final int totalMinutesStudied;
  final int totalXpEarned;
  final int todayMinutes;
  final int todaySessions;
  final int weekMinutes;
  final double averageSessionMinutes;

  PomodoroStatsDto({
    required this.totalSessions,
    required this.completedSessions,
    required this.totalMinutesStudied,
    required this.totalXpEarned,
    required this.todayMinutes,
    required this.todaySessions,
    required this.weekMinutes,
    required this.averageSessionMinutes,
  });

  factory PomodoroStatsDto.fromJson(Map<String, dynamic> json) {
    return PomodoroStatsDto(
      totalSessions: json['totalSessions'] ?? 0,
      completedSessions: json['completedSessions'] ?? 0,
      totalMinutesStudied: json['totalMinutesStudied'] ?? 0,
      totalXpEarned: json['totalXpEarned'] ?? 0,
      todayMinutes: json['todayMinutes'] ?? 0,
      todaySessions: json['todaySessions'] ?? 0,
      weekMinutes: json['weekMinutes'] ?? 0,
      averageSessionMinutes: (json['averageSessionMinutes'] ?? 0).toDouble(),
    );
  }
}

/// Backend CreateScheduleRequest için DTO
class CreateScheduleRequest {
  final int subjectId;
  final int dayOfWeek; // 0=Pazar, 1=Pazartesi...
  final String startTime; // "09:00" formatında
  final String endTime; // "10:30" formatında
  final String? topic;

  CreateScheduleRequest({
    required this.subjectId,
    required this.dayOfWeek,
    required this.startTime,
    required this.endTime,
    this.topic,
  });

  Map<String, dynamic> toJson() => {
        'subjectId': subjectId,
        'dayOfWeek': dayOfWeek,
        'startTime': startTime,
        'endTime': endTime,
        if (topic != null) 'topic': topic,
      };
}

/// Backend UpdateScheduleRequest için DTO
class UpdateScheduleRequest {
  final int? subjectId;
  final int? dayOfWeek;
  final String? startTime;
  final String? endTime;
  final String? topic;
  final bool? isActive;

  UpdateScheduleRequest({
    this.subjectId,
    this.dayOfWeek,
    this.startTime,
    this.endTime,
    this.topic,
    this.isActive,
  });

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    if (subjectId != null) map['subjectId'] = subjectId;
    if (dayOfWeek != null) map['dayOfWeek'] = dayOfWeek;
    if (startTime != null) map['startTime'] = startTime;
    if (endTime != null) map['endTime'] = endTime;
    if (topic != null) map['topic'] = topic;
    if (isActive != null) map['isActive'] = isActive;
    return map;
  }
}

/// Backend StudyScheduleDto için model
class StudyScheduleDto {
  final int id;
  final int subjectId;
  final String subjectName;
  final String subjectShortName;
  final String? subjectColorHex;
  final int dayOfWeek;
  final String dayName;
  final String startTime;
  final String endTime;
  final int durationMinutes;
  final String? topic;
  final bool isActive;

  StudyScheduleDto({
    required this.id,
    required this.subjectId,
    required this.subjectName,
    required this.subjectShortName,
    this.subjectColorHex,
    required this.dayOfWeek,
    required this.dayName,
    required this.startTime,
    required this.endTime,
    required this.durationMinutes,
    this.topic,
    required this.isActive,
  });

  factory StudyScheduleDto.fromJson(Map<String, dynamic> json) {
    return StudyScheduleDto(
      id: json['id'] ?? 0,
      subjectId: json['subjectId'] ?? 0,
      subjectName: json['subjectName'] ?? '',
      subjectShortName: json['subjectShortName'] ?? '',
      subjectColorHex: json['subjectColorHex'],
      dayOfWeek: json['dayOfWeek'] ?? 0,
      dayName: json['dayName'] ?? '',
      startTime: json['startTime'] ?? '',
      endTime: json['endTime'] ?? '',
      durationMinutes: json['durationMinutes'] ?? 0,
      topic: json['topic'],
      isActive: json['isActive'] ?? true,
    );
  }
}

/// Backend DailyScheduleDto için model
class DailyScheduleDto {
  final int dayOfWeek;
  final String dayName;
  final List<StudyScheduleDto> schedules;
  final int totalMinutes;

  DailyScheduleDto({
    required this.dayOfWeek,
    required this.dayName,
    required this.schedules,
    required this.totalMinutes,
  });

  factory DailyScheduleDto.fromJson(Map<String, dynamic> json) {
    return DailyScheduleDto(
      dayOfWeek: json['dayOfWeek'] ?? 0,
      dayName: json['dayName'] ?? '',
      schedules: (json['schedules'] as List? ?? [])
          .map((s) => StudyScheduleDto.fromJson(s))
          .toList(),
      totalMinutes: json['totalMinutes'] ?? 0,
    );
  }
}

