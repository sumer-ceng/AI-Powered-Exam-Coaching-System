class Homework {
  final int id;
  final String subject;
  final String topic;
  final String description;
  final DateTime dueDate;
  final bool isCompleted;
  final String? teacherName;
  final String? classroomName;
  final String? submissionNotes;
  final String? submissionFileUrl;
  final int? grade;
  final String? feedback;

  Homework({
    required this.id,
    required this.subject,
    required this.topic,
    required this.description,
    required this.dueDate,
    required this.isCompleted,
    this.teacherName,
    this.classroomName,
    this.submissionNotes,
    this.submissionFileUrl,
    this.grade,
    this.feedback,
  });

  factory Homework.fromJson(Map<String, dynamic> json) {
    final rawDue = json['dueDate'] ?? json['DueDate'];
    return Homework(
      id: (json['id'] ?? json['Id'] ?? 0) as int,
      subject: (json['subject'] ?? json['Subject'] ?? '') as String,
      topic: (json['topic'] ?? json['Topic'] ?? '') as String,
      description: (json['description'] ?? json['Description'] ?? '') as String,
      dueDate: rawDue != null ? DateTime.tryParse(rawDue.toString()) ?? DateTime.now() : DateTime.now(),
      isCompleted: (json['isCompleted'] ?? json['IsCompleted'] ?? false) as bool,
      teacherName: (json['teacherName'] ?? json['TeacherName']) as String?,
      classroomName: (json['classroomName'] ?? json['ClassroomName']) as String?,
      submissionNotes: (json['submissionNotes'] ?? json['SubmissionNotes']) as String?,
      submissionFileUrl: (json['submissionFileUrl'] ?? json['SubmissionFileUrl']) as String?,
      grade: (json['grade'] ?? json['Grade']) as int?,
      feedback: (json['feedback'] ?? json['Feedback']) as String?,
    );
  }
}

