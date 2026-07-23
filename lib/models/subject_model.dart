class Subject {
  final int id;
  final String name;
  final String shortName;
  final String? colorHex;
  final String? examType;
  final int? maxQuestions;
  final bool isActive;

  Subject({
    required this.id,
    required this.name,
    required this.shortName,
    this.colorHex,
    this.examType,
    this.maxQuestions,
    required this.isActive,
  });

  factory Subject.fromJson(Map<String, dynamic> json) {
    return Subject(
      id: json['id'],
      name: json['name'],
      shortName: json['shortName'],
      colorHex: json['colorHex'],
      examType: json['examType'],
      maxQuestions: json['maxQuestions'],
      isActive: json['isActive'] ?? true,
    );
  }
}
