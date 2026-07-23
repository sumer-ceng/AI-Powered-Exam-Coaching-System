enum AttendanceStatus { present, absent, pending }

class RemedialStudent {
  final int id;
  final String name;
  final int examScore;
  final String level;

  const RemedialStudent({
    required this.id,
    required this.name,
    required this.examScore,
    required this.level,
  });

  factory RemedialStudent.fromJson(Map<String, dynamic> json) {
    return RemedialStudent(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      examScore: json['examScore'] ?? 0,
      level: json['level'] ?? 'Başlangıç',
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'examScore': examScore,
    'level': level,
  };
}

class RemedialLesson {
  final String id;
  final String teacherId;
  final String teacherName;
  final String topic;
  final String classroomId;
  final String classroomName;
  final String timeSlot;
  final bool isBlockSession;
  final bool isClassStudy;
  final List<RemedialStudent> students;
  final Map<int, AttendanceStatus> attendance; // Maps studentId to AttendanceStatus

  RemedialLesson({
    required this.id,
    required this.teacherId,
    required this.teacherName,
    required this.topic,
    required this.classroomId,
    required this.classroomName,
    required this.timeSlot,
    required this.isBlockSession,
    required this.isClassStudy,
    required this.students,
    required this.attendance,
  });

  RemedialLesson copyWith({
    String? id,
    String? teacherId,
    String? teacherName,
    String? topic,
    String? classroomId,
    String? classroomName,
    String? timeSlot,
    bool? isBlockSession,
    bool? isClassStudy,
    List<RemedialStudent>? students,
    Map<int, AttendanceStatus>? attendance,
  }) {
    return RemedialLesson(
      id: id ?? this.id,
      teacherId: teacherId ?? this.teacherId,
      teacherName: teacherName ?? this.teacherName,
      topic: topic ?? this.topic,
      classroomId: classroomId ?? this.classroomId,
      classroomName: classroomName ?? this.classroomName,
      timeSlot: timeSlot ?? this.timeSlot,
      isBlockSession: isBlockSession ?? this.isBlockSession,
      isClassStudy: isClassStudy ?? this.isClassStudy,
      students: students ?? this.students,
      attendance: attendance ?? this.attendance,
    );
  }

  factory RemedialLesson.fromJson(Map<String, dynamic> json) {
    var rawStudents = json['students'] as List? ?? [];
    List<RemedialStudent> studentsList = rawStudents
        .map((s) => RemedialStudent.fromJson(s as Map<String, dynamic>))
        .toList();

    var rawAttendance = json['attendance'] as Map<String, dynamic>? ?? {};
    Map<int, AttendanceStatus> attendanceMap = {};
    rawAttendance.forEach((key, value) {
      int? studentId = int.tryParse(key);
      if (studentId != null) {
        AttendanceStatus status = AttendanceStatus.pending;
        if (value == 'present' || value == 'katildi' || value == 'AttendanceStatus.present') {
          status = AttendanceStatus.present;
        } else if (value == 'absent' || value == 'katilmadi' || value == 'AttendanceStatus.absent') {
          status = AttendanceStatus.absent;
        }
        attendanceMap[studentId] = status;
      }
    });

    return RemedialLesson(
      id: (json['id'] ?? '').toString(),
      teacherId: (json['teacherId'] ?? '').toString(),
      teacherName: json['teacherName'] ?? '',
      topic: json['topic'] ?? '',
      classroomId: (json['classroomId'] ?? '').toString(),
      classroomName: json['classroomName'] ?? '',
      timeSlot: json['timeSlot'] ?? '',
      isBlockSession: json['isBlockSession'] ?? false,
      isClassStudy: json['isClassStudy'] ?? false,
      students: studentsList,
      attendance: attendanceMap,
    );
  }

  Map<String, dynamic> toJson() {
    Map<String, String> attendanceJson = {};
    attendance.forEach((key, value) {
      String statusStr = 'pending';
      if (value == AttendanceStatus.present) {
        statusStr = 'present';
      } else if (value == AttendanceStatus.absent) {
        statusStr = 'absent';
      }
      attendanceJson[key.toString()] = statusStr;
    });

    return {
      'id': id,
      'teacherId': teacherId,
      'teacherName': teacherName,
      'topic': topic,
      'classroomId': classroomId,
      'classroomName': classroomName,
      'timeSlot': timeSlot,
      'isBlockSession': isBlockSession,
      'isClassStudy': isClassStudy,
      'students': students.map((s) => s.toJson()).toList(),
      'attendance': attendanceJson,
    };
  }
}
