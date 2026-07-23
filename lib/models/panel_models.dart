class Classroom {
  final int id;
  final String name;
  final String? description;
  final int studentCount;

  Classroom({
    required this.id,
    required this.name,
    this.description,
    this.studentCount = 0,
  });

  factory Classroom.fromJson(Map<String, dynamic> json) {
    return Classroom(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      description: json['description'] as String?,
      studentCount: json['studentCount'] ?? 0,
    );
  }
}

class ClassroomStudent {
  final int id;
  final String name;
  final String? surname;
  final String? avatarUrl;
  final String? targetExam;

  ClassroomStudent({
    required this.id,
    required this.name,
    this.surname,
    this.avatarUrl,
    this.targetExam,
  });

  String get fullName => surname != null && surname!.isNotEmpty
      ? '$name $surname'
      : name;

  factory ClassroomStudent.fromJson(Map<String, dynamic> json) {
    return ClassroomStudent(
      id: json['id'] ?? json['studentId'] ?? 0,
      name: json['name'] ?? json['studentName'] ?? '',
      surname: json['surname'] as String?,
      avatarUrl: json['avatarUrl'] as String?,
      targetExam: json['targetExam'] as String?,
    );
  }
}

class CreateClassroomRequest {
  final String name;
  final String? description;

  CreateClassroomRequest({required this.name, this.description});

  Map<String, dynamic> toJson() => {
    'name': name,
    if (description != null) 'description': description,
  };
}

class CreateAnnouncementRequest {
  final int? classroomId;
  final int? userId;
  final int? parentId;
  final String title;
  final String content;
  final String? targetAudience;

  CreateAnnouncementRequest({
    this.classroomId,
    this.userId,
    this.parentId,
    required this.title,
    required this.content,
    this.targetAudience,
  });

  Map<String, dynamic> toJson() => {
    if (classroomId != null) 'classroomId': classroomId,
    if (userId != null) 'userId': userId,
    if (parentId != null) 'parentId': parentId,
    'title': title,
    'message': content,
    if (targetAudience != null) 'targetAudience': targetAudience,
  };
}

class AnnouncementResponse {
  final int id;
  final int teacherId;
  final String? teacherName;
  final String title;
  final String message;
  final DateTime createdAt;
  final int? classroomId;
  final String? classroomName;
  final int? userId;
  final String? userName;
  final String? targetAudience;

  AnnouncementResponse({
    required this.id,
    required this.teacherId,
    this.teacherName,
    required this.title,
    required this.message,
    required this.createdAt,
    this.classroomId,
    this.classroomName,
    this.userId,
    this.userName,
    this.targetAudience,
  });

  factory AnnouncementResponse.fromJson(Map<String, dynamic> json) {
    return AnnouncementResponse(
      id: json['id'] ?? 0,
      teacherId: json['teacherId'] ?? 0,
      teacherName: json['teacherName'] as String?,
      title: json['title'] ?? '',
      message: json['message'] ?? '',
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString()) ?? DateTime.now()
          : DateTime.now(),
      classroomId: json['classroomId'] as int?,
      classroomName: json['classroomName'] as String?,
      userId: json['userId'] as int?,
      userName: json['userName'] as String?,
      targetAudience: json['targetAudience'] as String?,
    );
  }
}

class CreateHomeworkRequest {
  final int? classroomId;
  final int? userId;
  final String subject;
  final String topic;
  final String? description;
  final DateTime dueDate;

  CreateHomeworkRequest({
    this.classroomId,
    this.userId,
    required this.subject,
    required this.topic,
    this.description,
    required this.dueDate,
  });

  Map<String, dynamic> toJson() => {
    if (classroomId != null) 'classroomId': classroomId,
    if (userId != null) 'userId': userId,
    'subject': subject,
    'topic': topic,
    if (description != null) 'description': description,
    'dueDate': dueDate.toUtc().toIso8601String(),
  };
}

class HomeworkResponse {
  final int id;
  final int teacherId;
  final String? teacherName;
  final String subject;
  final String topic;
  final String? description;
  final DateTime dueDate;
  final DateTime createdAt;
  final int? classroomId;
  final String? classroomName;
  final int? userId;
  final String? userName;
  final bool isCompleted;

  HomeworkResponse({
    required this.id,
    required this.teacherId,
    this.teacherName,
    required this.subject,
    required this.topic,
    this.description,
    required this.dueDate,
    required this.createdAt,
    this.classroomId,
    this.classroomName,
    this.userId,
    this.userName,
    this.isCompleted = false,
  });

  factory HomeworkResponse.fromJson(Map<String, dynamic> json) {
    return HomeworkResponse(
      id: json['id'] ?? 0,
      teacherId: json['teacherId'] ?? 0,
      teacherName: json['teacherName'] as String?,
      subject: json['subject'] ?? '',
      topic: json['topic'] ?? '',
      description: json['description'] as String?,
      dueDate: json['dueDate'] != null
          ? DateTime.tryParse(json['dueDate'].toString()) ?? DateTime.now()
          : DateTime.now(),
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString()) ?? DateTime.now()
          : DateTime.now(),
      classroomId: json['classroomId'] as int?,
      classroomName: json['classroomName'] as String?,
      userId: json['userId'] as int?,
      userName: json['userName'] as String?,
      isCompleted: json['isCompleted'] ?? false,
    );
  }
}

class HomeworkStudentStatus {
  final int studentId;
  final String studentName;
  final String? avatarUrl;
  final bool isCompleted;
  final DateTime? completedAt;
  final String? submissionFileUrl;
  final String? submissionNotes;
  final int? grade;
  final String? feedback;

  HomeworkStudentStatus({
    required this.studentId,
    required this.studentName,
    this.avatarUrl,
    required this.isCompleted,
    this.completedAt,
    this.submissionFileUrl,
    this.submissionNotes,
    this.grade,
    this.feedback,
  });

  factory HomeworkStudentStatus.fromJson(Map<String, dynamic> json) {
    return HomeworkStudentStatus(
      studentId: json['studentId'] ?? 0,
      studentName: json['studentName'] ?? '',
      avatarUrl: json['avatarUrl'] as String?,
      isCompleted: json['isCompleted'] ?? false,
      completedAt: json['completedAt'] != null
          ? DateTime.tryParse(json['completedAt'].toString())
          : null,
      submissionFileUrl: json['submissionFileUrl'] as String?,
      submissionNotes: json['submissionNotes'] as String?,
      grade: json['grade'] as int?,
      feedback: json['feedback'] as String?,
    );
  }
}

class StudentPerformance {
  final int studentId;
  final String studentName;
  final String? avatarUrl;
  final int totalTrialExams;
  final double averageNetScore;
  final String? targetExam;

  StudentPerformance({
    required this.studentId,
    required this.studentName,
    this.avatarUrl,
    required this.totalTrialExams,
    required this.averageNetScore,
    this.targetExam,
  });

  factory StudentPerformance.fromJson(Map<String, dynamic> json) {
    return StudentPerformance(
      studentId: json['studentId'] ?? 0,
      studentName: json['studentName'] ?? '',
      avatarUrl: json['avatarUrl'] as String?,
      totalTrialExams: json['totalTrialExams'] ?? 0,
      averageNetScore: (json['averageNetScore'] ?? 0).toDouble(),
      targetExam: json['targetExam'] as String?,
    );
  }
}

class CreateTrialExamRequest {
  final int trialId;
  
  CreateTrialExamRequest({required this.trialId});

  Map<String, dynamic> toJson() => {'trialId': trialId};
}

class AppointmentResponse {
  final int id;
  final int teacherId;
  final int studentId;
  final String? studentName;
  final String requesterType;
  final String status;
  final DateTime? appointmentDate;
  final String? notes;
  final String? teacherNotes;
  final DateTime createdAt;

  AppointmentResponse({
    required this.id,
    required this.teacherId,
    required this.studentId,
    this.studentName,
    required this.requesterType,
    required this.status,
    this.appointmentDate,
    this.notes,
    this.teacherNotes,
    required this.createdAt,
  });

  factory AppointmentResponse.fromJson(Map<String, dynamic> json) {
    return AppointmentResponse(
      id: json['id'] ?? 0,
      teacherId: json['teacherId'] ?? 0,
      studentId: json['studentId'] ?? 0,
      studentName: json['studentName'] as String?,
      requesterType: json['requesterType'] ?? 'Student',
      status: json['status'] ?? 'Pending',
      appointmentDate: json['appointmentDate'] != null
          ? DateTime.tryParse(json['appointmentDate'].toString())
          : null,
      notes: json['notes'] as String?,
      teacherNotes: json['teacherNotes'] as String?,
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString()) ?? DateTime.now()
          : DateTime.now(),
    );
  }
}
