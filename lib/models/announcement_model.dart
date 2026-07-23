class Announcement {
  final int id;
  final String title;
  final String content;
  final DateTime createdAt;
  final String? teacherName;
  final String? classroomName;

  Announcement({
    required this.id,
    required this.title,
    required this.content,
    required this.createdAt,
    this.teacherName,
    this.classroomName,
  });

  factory Announcement.fromJson(Map<String, dynamic> json) {
    return Announcement(
      id: json['id'] ?? 0,
      title: json['title'] ?? '',
      content: json['content'] ?? '',
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt']) ?? DateTime.now()
          : DateTime.now(),
      teacherName: json['teacherName'] as String?,
      classroomName: json['classroomName'] as String?,
    );
  }
}
