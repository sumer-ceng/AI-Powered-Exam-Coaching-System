import 'sis_models.dart';

class ParentDashboard {
  final String parentName;
  final String studentName;
  final String aiSummary;
  final List<TrialExamProgress> trialExams;
  final List<UpcomingExam> upcomingExams;
  final StudentGradebookSummaryDto? officialGradeSummary;

  ParentDashboard({
    required this.parentName,
    required this.studentName,
    required this.aiSummary,
    required this.trialExams,
    required this.upcomingExams,
    this.officialGradeSummary,
  });

  factory ParentDashboard.fromJson(Map<String, dynamic> json) {
    final trialList = (json['trialExams'] as List? ?? [])
        .map((e) => TrialExamProgress.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
    final exams = (json['upcomingExams'] as List? ?? [])
        .map((e) => UpcomingExam.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();

    final gradeSummaryJson = json['officialGradeSummary'] ?? json['OfficialGradeSummary'];
    final officialGradeSummary = gradeSummaryJson != null
        ? StudentGradebookSummaryDto.fromJson(Map<String, dynamic>.from(gradeSummaryJson as Map))
        : null;

    return ParentDashboard(
      parentName: json['parentName']?.toString() ?? '',
      studentName: json['studentName']?.toString() ?? '',
      aiSummary: json['aiSummary']?.toString() ?? '',
      trialExams: trialList,
      upcomingExams: exams,
      officialGradeSummary: officialGradeSummary,
    );
  }
}

/// Ders bazlı net bilgisi – veli paneli için
class SubjectScoreInfo {
  final String subjectName;
  final String subjectShortName;
  final int correctAnswers;
  final int wrongAnswers;
  final int emptyAnswers;
  final double netScore;

  SubjectScoreInfo({
    required this.subjectName,
    required this.subjectShortName,
    required this.correctAnswers,
    required this.wrongAnswers,
    required this.emptyAnswers,
    required this.netScore,
  });

  factory SubjectScoreInfo.fromJson(Map<String, dynamic> json) {
    return SubjectScoreInfo(
      subjectName: json['subjectName']?.toString() ?? '',
      subjectShortName: json['subjectShortName']?.toString() ?? '',
      correctAnswers: (json['correctAnswers'] as num?)?.toInt() ?? 0,
      wrongAnswers: (json['wrongAnswers'] as num?)?.toInt() ?? 0,
      emptyAnswers: (json['emptyAnswers'] as num?)?.toInt() ?? 0,
      netScore: (json['netScore'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

class TrialExamProgress {
  final int id;
  final String dateLabel;
  final String examType;
  final double totalScore;
  final List<SubjectScoreInfo> subjectScores;

  TrialExamProgress({
    required this.id,
    required this.dateLabel,
    required this.examType,
    required this.totalScore,
    this.subjectScores = const [],
  });

  factory TrialExamProgress.fromJson(Map<String, dynamic> json) {
    final scores = (json['subjectScores'] as List? ?? [])
        .map((e) => SubjectScoreInfo.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
    return TrialExamProgress(
      id: (json['id'] as num?)?.toInt() ?? 0,
      dateLabel: json['dateLabel']?.toString() ?? '',
      examType: json['examType']?.toString() ?? '',
      totalScore: (json['totalScore'] as num?)?.toDouble() ?? 0.0,
      subjectScores: scores,
    );
  }
}

class UpcomingExam {
  final int id;
  final String title;
  final String description;
  final DateTime examDate;

  UpcomingExam({
    required this.id,
    required this.title,
    required this.description,
    required this.examDate,
  });

  factory UpcomingExam.fromJson(Map<String, dynamic> json) {
    return UpcomingExam(
      id: (json['id'] as num?)?.toInt() ?? 0,
      title: json['title']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      examDate: DateTime.tryParse(json['examDate']?.toString() ?? '') ?? DateTime.now(),
    );
  }
}

class Appointment {
  final int id;
  final int teacherId;
  final String teacherName;
  final int studentId;
  final String studentName;
  final String requesterType;
  final String status;
  final DateTime? appointmentDate;
  final String? startTime;
  final String? endTime;
  final String? notes;
  final String? teacherNotes;
  final String? meetingUrl;

  Appointment({
    required this.id,
    required this.teacherId,
    required this.teacherName,
    required this.studentId,
    required this.studentName,
    required this.requesterType,
    required this.status,
    this.appointmentDate,
    this.startTime,
    this.endTime,
    this.notes,
    this.teacherNotes,
    this.meetingUrl,
  });

  factory Appointment.fromJson(Map<String, dynamic> json) {
    final rawDate = json['appointmentDate']?.toString();
    return Appointment(
      id: (json['id'] as num?)?.toInt() ?? 0,
      teacherId: (json['teacherId'] as num?)?.toInt() ?? 0,
      teacherName: json['teacherName']?.toString() ?? '',
      studentId: (json['studentId'] as num?)?.toInt() ?? 0,
      studentName: json['studentName']?.toString() ?? '',
      requesterType: json['requesterType']?.toString() ?? '',
      status: json['status']?.toString() ?? '',
      appointmentDate: rawDate != null ? DateTime.tryParse(rawDate) : null,
      startTime: json['startTime']?.toString(),
      endTime: json['endTime']?.toString(),
      notes: json['notes']?.toString(),
      teacherNotes: json['teacherNotes']?.toString(),
      meetingUrl: json['meetingUrl']?.toString(),
    );
  }
}

class ParentMessage {
  final int id;
  final String senderName;
  final String content;
  final DateTime sentAt;
  final bool isRead;

  ParentMessage({
    required this.id,
    required this.senderName,
    required this.content,
    required this.sentAt,
    required this.isRead,
  });

  factory ParentMessage.fromJson(Map<String, dynamic> json) {
    // Backend returns AnnouncementDto with teacherName, message, createdAt fields
    final senderName = json['teacherName']?.toString() 
        ?? json['senderName']?.toString() 
        ?? 'Sistem';
    final content = json['message']?.toString() 
        ?? json['content']?.toString() 
        ?? '';
    final rawDate = json['createdAt']?.toString() 
        ?? json['sentAt']?.toString() 
        ?? '';
    // title can be prepended to content for display
    final title = json['title']?.toString();
    final displayContent = (title != null && title.isNotEmpty && !content.startsWith(title))
        ? '$title: $content'
        : content;

    return ParentMessage(
      id: (json['id'] as num?)?.toInt() ?? 0,
      senderName: senderName,
      content: displayContent,
      sentAt: DateTime.tryParse(rawDate) ?? DateTime.now(),
      isRead: json['isRead'] as bool? ?? false,
    );
  }
}

/// Matches backend DailyScheduleDto — a day's schedule with a list of study items
class DailySchedule {
  final int dayOfWeek;
  final String dayName;
  final List<DailyScheduleItem> schedules;
  final int totalMinutes;

  DailySchedule({
    required this.dayOfWeek,
    required this.dayName,
    required this.schedules,
    required this.totalMinutes,
  });

  factory DailySchedule.fromJson(Map<String, dynamic> json) {
    final scheduleList = (json['schedules'] as List? ?? [])
        .map((e) => DailyScheduleItem.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
    return DailySchedule(
      dayOfWeek: (json['dayOfWeek'] as num?)?.toInt() ?? 0,
      dayName: json['dayName']?.toString() ?? '',
      schedules: scheduleList,
      totalMinutes: (json['totalMinutes'] as num?)?.toInt() ?? 0,
    );
  }
}

/// Matches backend StudyScheduleDto inside DailyScheduleDto
class DailyScheduleItem {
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

  DailyScheduleItem({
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

  factory DailyScheduleItem.fromJson(Map<String, dynamic> json) {
    return DailyScheduleItem(
      id: (json['id'] as num?)?.toInt() ?? 0,
      subjectId: (json['subjectId'] as num?)?.toInt() ?? 0,
      subjectName: json['subjectName']?.toString() ?? '',
      subjectShortName: json['subjectShortName']?.toString() ?? '',
      subjectColorHex: json['subjectColorHex']?.toString(),
      dayOfWeek: (json['dayOfWeek'] as num?)?.toInt() ?? 0,
      dayName: json['dayName']?.toString() ?? '',
      startTime: json['startTime']?.toString() ?? '',
      endTime: json['endTime']?.toString() ?? '',
      durationMinutes: (json['durationMinutes'] as num?)?.toInt() ?? 0,
      topic: json['topic']?.toString(),
      isActive: json['isActive'] as bool? ?? true,
    );
  }
}

class Homework {
  final int id;
  final int teacherId;
  final String teacherName;
  final String subject;
  final String topic;
  final String? description;
  final DateTime dueDate;
  final DateTime createdAt;
  final int? classroomId;
  final String? classroomName;
  final bool isCompleted;

  Homework({
    required this.id,
    required this.teacherId,
    required this.teacherName,
    required this.subject,
    required this.topic,
    this.description,
    required this.dueDate,
    required this.createdAt,
    this.classroomId,
    this.classroomName,
    required this.isCompleted,
  });

  factory Homework.fromJson(Map<String, dynamic> json) {
    final rawDueDate = json['dueDate']?.toString() ?? '';
    final rawCreatedAt = json['createdAt']?.toString() ?? '';
    return Homework(
      id: (json['id'] as num?)?.toInt() ?? 0,
      teacherId: (json['teacherId'] as num?)?.toInt() ?? 0,
      teacherName: json['teacherName']?.toString() ?? 'Sistem',
      subject: json['subject']?.toString() ?? 'Genel',
      topic: json['topic']?.toString() ?? 'Ödev',
      description: json['description']?.toString(),
      dueDate: DateTime.tryParse(rawDueDate) ?? DateTime.now().add(const Duration(days: 2)),
      createdAt: DateTime.tryParse(rawCreatedAt) ?? DateTime.now(),
      classroomId: (json['classroomId'] as num?)?.toInt(),
      classroomName: json['classroomName']?.toString(),
      isCompleted: json['isCompleted'] as bool? ?? false,
    );
  }
}

class StudyStats {
  final int currentStreak;
  final int totalXp;
  final int dailyGoalMinutes;
  final int todayStudyMinutes;
  final List<int> weeklyStudyMinutes;

  StudyStats({
    required this.currentStreak,
    required this.totalXp,
    required this.dailyGoalMinutes,
    required this.todayStudyMinutes,
    required this.weeklyStudyMinutes,
  });

  factory StudyStats.fromJson(Map<String, dynamic> json) {
    final weeklyList = (json['weeklyStudyBreakdown'] as List? ?? json['weeklyStudyMinutes'] as List? ?? [45, 90, 120, 60, 150, 80, 0])
        .map((e) => (e as num).toInt())
        .toList();
    return StudyStats(
      currentStreak: (json['currentStreak'] as num?)?.toInt() ?? 0,
      totalXp: (json['totalXp'] as num?)?.toInt() ?? 0,
      dailyGoalMinutes: (json['dailyGoalMinutes'] as num?)?.toInt() ?? 120,
      todayStudyMinutes: (json['todayStudyMinutes'] as num?)?.toInt() ?? 0,
      weeklyStudyMinutes: weeklyList,
    );
  }
}

class TeacherInfo {
  final int id;
  final String name;
  final String subject;
  final String? avatarUrl;
  final double rating;
  final String nextSlot;
  final bool isAvailable;

  TeacherInfo({
    required this.id,
    required this.name,
    required this.subject,
    this.avatarUrl,
    required this.rating,
    required this.nextSlot,
    required this.isAvailable,
  });

  factory TeacherInfo.fromJson(Map<String, dynamic> json) {
    return TeacherInfo(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: json['name']?.toString() ?? 'Öğretmen',
      subject: json['subject']?.toString() ?? json['branch']?.toString() ?? 'Genel',
      avatarUrl: json['avatarUrl']?.toString(),
      rating: (json['rating'] as num?)?.toDouble() ?? 4.8,
      nextSlot: json['nextSlot']?.toString() ?? 'Müsaitlik bilgisi yok',
      isAvailable: json['isAvailable'] as bool? ?? true,
    );
  }
}

