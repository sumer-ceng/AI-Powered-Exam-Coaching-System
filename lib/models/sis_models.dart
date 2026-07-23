// Phase 2: Private School SIS / ERP DTO Models

// ==========================================
// 1. ATTENDANCE tracking
// ==========================================

class TakeAttendanceStudentItem {
  final int studentId;
  final String status; // "Present" | "Absent" | "Late" | "Excused"
  final bool isExcused;
  final String? excusedReason;
  final String? note;

  TakeAttendanceStudentItem({
    required this.studentId,
    required this.status,
    required this.isExcused,
    this.excusedReason,
    this.note,
  });

  Map<String, dynamic> toJson() => {
        'studentId': studentId,
        'status': status,
        'isExcused': isExcused,
        if (excusedReason != null) 'excusedReason': excusedReason,
        if (note != null) 'note': note,
      };
}

class TakeAttendanceRequestDto {
  final int classroomId;
  final String date; // ISO-8601 String
  final int periodNumber; // 0 = Tam Gün, 1..10 = Ders Saati
  final List<TakeAttendanceStudentItem> students;

  TakeAttendanceRequestDto({
    required this.classroomId,
    required this.date,
    required this.periodNumber,
    required this.students,
  });

  Map<String, dynamic> toJson() => {
        'classroomId': classroomId,
        'date': date,
        'periodNumber': periodNumber,
        'students': students.map((s) => s.toJson()).toList(),
      };
}

class UpdateExcusedStatusDto {
  final bool isExcused;
  final String? excusedReason;
  final String? note;

  UpdateExcusedStatusDto({
    required this.isExcused,
    this.excusedReason,
    this.note,
  });

  Map<String, dynamic> toJson() => {
        'isExcused': isExcused,
        if (excusedReason != null) 'excusedReason': excusedReason,
        if (note != null) 'note': note,
      };
}

class AttendanceRecordDto {
  final int id;
  final int studentId;
  final String studentName;
  final String studentSurname;
  final int classroomId;
  final String classroomName;
  final String date;
  final int periodNumber;
  final String status;
  final bool isExcused;
  final String? excusedReason;
  final String? note;

  AttendanceRecordDto({
    required this.id,
    required this.studentId,
    required this.studentName,
    required this.studentSurname,
    required this.classroomId,
    required this.classroomName,
    required this.date,
    required this.periodNumber,
    required this.status,
    required this.isExcused,
    this.excusedReason,
    this.note,
  });

  factory AttendanceRecordDto.fromJson(Map<String, dynamic> json) {
    return AttendanceRecordDto(
      id: json['id'] ?? 0,
      studentId: json['studentId'] ?? 0,
      studentName: json['studentName'] ?? '',
      studentSurname: json['studentSurname'] ?? '',
      classroomId: json['classroomId'] ?? 0,
      classroomName: json['classroomName'] ?? '',
      date: json['date'] ?? '',
      periodNumber: json['periodNumber'] ?? 0,
      status: json['status'] ?? 'Present',
      isExcused: json['isExcused'] ?? false,
      excusedReason: json['excusedReason'] as String?,
      note: json['note'] as String?,
    );
  }
}

class StudentAttendanceSummaryDto {
  final int studentId;
  final String studentName;
  final int totalExcused;
  final int totalUnexcused;
  final int totalLate;
  final List<AttendanceRecordDto> attendanceHistory;

  StudentAttendanceSummaryDto({
    required this.studentId,
    required this.studentName,
    required this.totalExcused,
    required this.totalUnexcused,
    required this.totalLate,
    required this.attendanceHistory,
  });

  factory StudentAttendanceSummaryDto.fromJson(Map<String, dynamic> json) {
    var list = json['attendanceHistory'] as List? ?? [];
    return StudentAttendanceSummaryDto(
      studentId: json['studentId'] ?? 0,
      studentName: json['studentName'] ?? '',
      totalExcused: json['totalExcused'] ?? 0,
      totalUnexcused: json['totalUnexcused'] ?? 0,
      totalLate: json['totalLate'] ?? 0,
      attendanceHistory: list.map((item) => AttendanceRecordDto.fromJson(item)).toList(),
    );
  }
}

// ==========================================
// 2. TIMETABLE & UNIFIED AGENDA
// ==========================================

class TimetableSlotDto {
  final int? id;
  final int dayOfWeek; // 1=Pazartesi, ..., 7=Pazar
  final int periodNumber; // 1..10
  final int? subjectId;
  final String subjectName;
  final int? teacherId;
  final String? teacherName;
  final String startTime; // "09:00"
  final String endTime; // "09:40"
  final String? roomOrLocation;

  TimetableSlotDto({
    this.id,
    required this.dayOfWeek,
    required this.periodNumber,
    this.subjectId,
    required this.subjectName,
    this.teacherId,
    this.teacherName,
    required this.startTime,
    required this.endTime,
    this.roomOrLocation,
  });

  factory TimetableSlotDto.fromJson(Map<String, dynamic> json) {
    return TimetableSlotDto(
      id: json['id'] as int?,
      dayOfWeek: json['dayOfWeek'] ?? 1,
      periodNumber: json['periodNumber'] ?? 1,
      subjectId: json['subjectId'] as int?,
      subjectName: json['subjectName'] ?? '',
      teacherId: json['teacherId'] as int?,
      teacherName: json['teacherName'] as String?,
      startTime: json['startTime'] ?? '09:00',
      endTime: json['endTime'] ?? '09:40',
      roomOrLocation: json['roomOrLocation'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        if (id != null) 'id': id,
        'dayOfWeek': dayOfWeek,
        'periodNumber': periodNumber,
        if (subjectId != null) 'subjectId': subjectId,
        'subjectName': subjectName,
        if (teacherId != null) 'teacherId': teacherId,
        if (teacherName != null) 'teacherName': teacherName,
        'startTime': startTime,
        'endTime': endTime,
        if (roomOrLocation != null) 'roomOrLocation': roomOrLocation,
      };
}

class CreateOrUpdateTimetableDto {
  final int classroomId;
  final List<TimetableSlotDto> slots;

  CreateOrUpdateTimetableDto({
    required this.classroomId,
    required this.slots,
  });

  Map<String, dynamic> toJson() => {
        'classroomId': classroomId,
        'slots': slots.map((s) => s.toJson()).toList(),
      };
}

class DailyAgendaItemDto {
  final String itemType; // "Lesson" | "Appointment" | "Homework" | "StudySchedule"
  final String startTime;
  final String endTime;
  final String title;
  final String description;
  final String relatedPersonName;
  final String? location;
  final bool isConflict;

  DailyAgendaItemDto({
    required this.itemType,
    required this.startTime,
    required this.endTime,
    required this.title,
    required this.description,
    required this.relatedPersonName,
    this.location,
    required this.isConflict,
  });

  factory DailyAgendaItemDto.fromJson(Map<String, dynamic> json) {
    return DailyAgendaItemDto(
      itemType: json['itemType'] ?? 'Lesson',
      startTime: json['startTime'] ?? '',
      endTime: json['endTime'] ?? '',
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      relatedPersonName: json['relatedPersonName'] ?? '',
      location: json['location'] as String?,
      isConflict: json['isConflict'] ?? false,
    );
  }
}

// ==========================================
// 3. GRADEBOOK & REPORT CARD
// ==========================================

class CreateOfficialExamDto {
  final int classroomId;
  final int? subjectId;
  final String subjectName;
  final String semester; // "1. Dönem" | "2. Dönem"
  final String examType; // "1. Yazılı" | "2. Yazılı" | "Proje" | "Performans"
  final String? examDate;
  final int maxScore; // default 100
  final double weight; // default 1.0

  CreateOfficialExamDto({
    required this.classroomId,
    this.subjectId,
    required this.subjectName,
    required this.semester,
    required this.examType,
    this.examDate,
    this.maxScore = 100,
    this.weight = 1.0,
  });

  Map<String, dynamic> toJson() => {
        'classroomId': classroomId,
        if (subjectId != null) 'subjectId': subjectId,
        'subjectName': subjectName,
        'semester': semester,
        'examType': examType,
        if (examDate != null) 'examDate': examDate,
        'maxScore': maxScore,
        'weight': weight,
      };
}

class StudentExamScoreItem {
  final int studentId;
  final double? score;
  final bool isAbsent;
  final String? teacherFeedback;

  StudentExamScoreItem({
    required this.studentId,
    this.score,
    required this.isAbsent,
    this.teacherFeedback,
  });

  Map<String, dynamic> toJson() => {
        'studentId': studentId,
        if (score != null) 'score': score,
        'isAbsent': isAbsent,
        if (teacherFeedback != null) 'teacherFeedback': teacherFeedback,
      };

  factory StudentExamScoreItem.fromJson(Map<String, dynamic> json) {
    return StudentExamScoreItem(
      studentId: json['studentId'] ?? 0,
      score: json['score'] != null ? (json['score'] as num).toDouble() : null,
      isAbsent: json['isAbsent'] ?? false,
      teacherFeedback: json['teacherFeedback'] as String?,
    );
  }
}

class SubmitExamScoresDto {
  final int officialExamId;
  final List<StudentExamScoreItem> scores;

  SubmitExamScoresDto({
    required this.officialExamId,
    required this.scores,
  });

  Map<String, dynamic> toJson() => {
        'officialExamId': officialExamId,
        'scores': scores.map((s) => s.toJson()).toList(),
      };
}

class OfficialExamResultDto {
  final int officialExamId;
  final String examType;
  final String? examDate;
  final double? score;
  final int maxScore;
  final double weight;
  final bool isAbsent;
  final String? teacherFeedback;

  OfficialExamResultDto({
    required this.officialExamId,
    required this.examType,
    this.examDate,
    this.score,
    required this.maxScore,
    required this.weight,
    required this.isAbsent,
    this.teacherFeedback,
  });

  factory OfficialExamResultDto.fromJson(Map<String, dynamic> json) {
    return OfficialExamResultDto(
      officialExamId: json['officialExamId'] ?? 0,
      examType: json['examType'] ?? '',
      examDate: json['examDate'] as String?,
      score: json['score'] != null ? (json['score'] as num).toDouble() : null,
      maxScore: (json['maxScore'] as num?)?.toInt() ?? 100,
      weight: (json['weight'] as num?)?.toDouble() ?? 1.0,
      isAbsent: json['isAbsent'] ?? false,
      teacherFeedback: json['teacherFeedback'] as String?,
    );
  }
}

class SubjectGradeSummaryDto {
  final int? subjectId;
  final String subjectName;
  final double subjectAverage;
  final List<OfficialExamResultDto> exams;

  SubjectGradeSummaryDto({
    this.subjectId,
    required this.subjectName,
    required this.subjectAverage,
    required this.exams,
  });

  factory SubjectGradeSummaryDto.fromJson(Map<String, dynamic> json) {
    var list = json['exams'] as List? ?? [];
    return SubjectGradeSummaryDto(
      subjectId: json['subjectId'] as int?,
      subjectName: json['subjectName'] ?? '',
      subjectAverage: (json['subjectAverage'] as num?)?.toDouble() ?? 0.0,
      exams: list.map((item) => OfficialExamResultDto.fromJson(item)).toList(),
    );
  }
}

class ReportCardDto {
  final int studentId;
  final String studentName;
  final String classroomName;
  final String semester;
  final double semesterGpa;
  final List<SubjectGradeSummaryDto> subjectGrades;
  final StudentAttendanceSummaryDto attendanceSummary;
  final String? counselorFeedback;
  final String generatedAt;

  ReportCardDto({
    required this.studentId,
    required this.studentName,
    required this.classroomName,
    required this.semester,
    required this.semesterGpa,
    required this.subjectGrades,
    required this.attendanceSummary,
    this.counselorFeedback,
    required this.generatedAt,
  });

  factory ReportCardDto.fromJson(Map<String, dynamic> json) {
    var gradesList = json['subjectGrades'] as List? ?? [];
    return ReportCardDto(
      studentId: json['studentId'] ?? 0,
      studentName: json['studentName'] ?? '',
      classroomName: json['classroomName'] ?? '',
      semester: json['semester'] ?? '',
      semesterGpa: (json['semesterGpa'] as num?)?.toDouble() ?? 0.0,
      subjectGrades: gradesList.map((item) => SubjectGradeSummaryDto.fromJson(item)).toList(),
      attendanceSummary: StudentAttendanceSummaryDto.fromJson(json['attendanceSummary'] ?? {}),
      counselorFeedback: json['counselorFeedback'] as String?,
      generatedAt: json['generatedAt'] ?? '',
    );
  }
}

class StudentGradebookSummaryDto {
  final int studentId;
  final String studentName;
  final String semester;
  final List<SubjectGradeSummaryDto> subjectSummaries;
  final double overallSemesterGpa;

  StudentGradebookSummaryDto({
    required this.studentId,
    required this.studentName,
    required this.semester,
    required this.subjectSummaries,
    required this.overallSemesterGpa,
  });

  factory StudentGradebookSummaryDto.fromJson(Map<String, dynamic> json) {
    final list = (json['subjectSummaries'] ?? json['SubjectSummaries']) as List? ?? [];
    return StudentGradebookSummaryDto(
      studentId: json['studentId'] ?? json['StudentId'] ?? 0,
      studentName: json['studentName'] ?? json['StudentName'] ?? '',
      semester: json['semester'] ?? json['Semester'] ?? '',
      subjectSummaries: list.map<SubjectGradeSummaryDto>((item) => SubjectGradeSummaryDto.fromJson(Map<String, dynamic>.from(item as Map))).toList(),
      overallSemesterGpa: ((json['overallSemesterGpa'] ?? json['OverallSemesterGpa']) as num?)?.toDouble() ?? 0.0,
    );
  }
}
