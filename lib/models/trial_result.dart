import 'package:flutter/material.dart';

class TrialResult {
  final String id;
  final String name;
  final DateTime date;
  final Map<String, int> scores; // Subject -> net score
  final String type; // TYT, AYT, etc.
  
  TrialResult({
    required this.id,
    required this.name,
    required this.date,
    required this.scores,
    required this.type,
  });

  int get totalScore => scores.values.fold(0, (sum, score) => sum + score);

  factory TrialResult.fromJson(Map<String, dynamic> json) {
    return TrialResult(
      id: json['id'],
      name: json['name'],
      date: DateTime.parse(json['date']),
      scores: Map<String, int>.from(json['scores']),
      type: json['type'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'date': date.toIso8601String(),
      'scores': scores,
      'type': type,
    };
  }

  TrialResult copyWith({
    String? id,
    String? name,
    DateTime? date,
    Map<String, int>? scores,
    String? type,
  }) {
    return TrialResult(
      id: id ?? this.id,
      name: name ?? this.name,
      date: date ?? this.date,
      scores: scores ?? this.scores,
      type: type ?? this.type,
    );
  }
}

class Subject {
  final String name;
  final String shortName;
  final int maxQuestions;
  final Color color;
  
  const Subject({
    required this.name,
    required this.shortName,
    required this.maxQuestions,
    required this.color,
  });
  
  static const List<Subject> tytSubjects = [
    Subject(
      name: 'Türkçe',
      shortName: 'Türkçe',
      maxQuestions: 40,
      color: Color(0xFF1CB0F6),
    ),
    Subject(
      name: 'Matematik',
      shortName: 'Mat',
      maxQuestions: 40,
      color: Color(0xFF58CC02),
    ),
    Subject(
      name: 'Fen Bilimleri',
      shortName: 'Fen',
      maxQuestions: 20,
      color: Color(0xFFFF9600),
    ),
    Subject(
      name: 'Sosyal Bilimler',
      shortName: 'Sosyal',
      maxQuestions: 20,
      color: Color(0xFFCE82FF),
    ),
  ];
  
  static const List<Subject> aytSubjects = [
    Subject(
      name: 'Matematik',
      shortName: 'Mat',
      maxQuestions: 40,
      color: Color(0xFF58CC02),
    ),
    Subject(
      name: 'Fizik',
      shortName: 'Fizik',
      maxQuestions: 14,
      color: Color(0xFFFF9600),
    ),
    Subject(
      name: 'Kimya',
      shortName: 'Kimya',
      maxQuestions: 13,
      color: Color(0xFF1CB0F6),
    ),
    Subject(
      name: 'Biyoloji',
      shortName: 'Bio',
      maxQuestions: 13,
      color: Color(0xFF58CC02),
    ),
    Subject(
      name: 'Edebiyat',
      shortName: 'Edeb',
      maxQuestions: 24,
      color: Color(0xFFCE82FF),
    ),
    Subject(
      name: 'Tarih',
      shortName: 'Tarih',
      maxQuestions: 10,
      color: Color(0xFF4CAF50),
    ),
    Subject(
      name: 'Coğrafya',
      shortName: 'Coğ',
      maxQuestions: 6,
      color: Color(0xFF2196F3),
    ),
  ];
}
