class StudySchedule {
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

  StudySchedule({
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

  factory StudySchedule.fromJson(Map<String, dynamic> json) {
    return StudySchedule(
      id: json['id'],
      subjectId: json['subjectId'],
      subjectName: json['subjectName'],
      subjectShortName: json['subjectShortName'],
      subjectColorHex: json['subjectColorHex'],
      dayOfWeek: json['dayOfWeek'],
      dayName: json['dayName'],
      startTime: json['startTime'],
      endTime: json['endTime'],
      durationMinutes: json['durationMinutes'],
      topic: json['topic'],
      isActive: json['isActive'] ?? true,
    );
  }
}

class GenerateScheduleRequest {
  final int? targetWeeklyHours;
  final List<DailyAvailability> weeklyAvailability;
  final List<SubjectPreference> subjectPreferences;
  final List<String> weakTopics;
  final String examType;

  GenerateScheduleRequest({
    this.targetWeeklyHours,
    required this.weeklyAvailability,
    required this.subjectPreferences,
    this.weakTopics = const [],
    this.examType = 'TYT',
  });

  Map<String, dynamic> toJson() {
    return {
      'targetWeeklyHours': targetWeeklyHours,
      'weeklyAvailability': weeklyAvailability.map((e) => e.toJson()).toList(),
      'subjectPreferences': subjectPreferences.map((e) => e.toJson()).toList(),
      'weakTopics': weakTopics,
      'examType': examType,
    };
  }
}

class DailyAvailability {
  final int dayOfWeek;
  final List<String> timeSlots;

  DailyAvailability({
    required this.dayOfWeek,
    required this.timeSlots,
  });

  Map<String, dynamic> toJson() {
    return {
      'dayOfWeek': dayOfWeek,
      'timeSlots': timeSlots,
    };
  }
}

class SubjectPreference {
  final int subjectId;
  final String subjectName;
  final List<String> selectedTopics;

  SubjectPreference({
    required this.subjectId,
    required this.subjectName,
    required this.selectedTopics,
  });

  Map<String, dynamic> toJson() {
    return {
      'subjectId': subjectId,
      'subjectName': subjectName,
      'selectedTopics': selectedTopics,
    };
  }
}
