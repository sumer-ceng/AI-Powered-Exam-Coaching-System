import 'package:flutter/material.dart';

/// Backend SubjectScoreRequest için DTO
class SubjectScoreRequest {
  final int subjectId;
  final int correctAnswers;
  final int wrongAnswers;
  final int emptyAnswers;

  SubjectScoreRequest({
    required this.subjectId,
    this.correctAnswers = 0,
    this.wrongAnswers = 0,
    this.emptyAnswers = 0,
  });

  Map<String, dynamic> toJson() => {
        'subjectId': subjectId,
        'correctAnswers': correctAnswers,
        'wrongAnswers': wrongAnswers,
        'emptyAnswers': emptyAnswers,
      };
}

/// Backend CreateTrialExamRequest için DTO
class CreateTrialExamRequest {
  final String name;
  final String examType; // TYT veya AYT
  final DateTime examDate;
  final int? durationMinutes;
  final String? notes;
  final List<SubjectScoreRequest> subjectScores;

  CreateTrialExamRequest({
    required this.name,
    required this.examType,
    required this.examDate,
    this.durationMinutes,
    this.notes,
    required this.subjectScores,
  });

  Map<String, dynamic> toJson() => {
        'name': name,
        'examType': examType,
        'examDate': examDate.toIso8601String(),
        if (durationMinutes != null) 'durationMinutes': durationMinutes,
        if (notes != null) 'notes': notes,
        'subjectScores': subjectScores.map((s) => s.toJson()).toList(),
      };
}

/// Backend UpdateTrialExamRequest için DTO
class UpdateTrialExamRequest {
  final String? name;
  final DateTime? examDate;
  final int? durationMinutes;
  final String? notes;
  final List<SubjectScoreRequest>? subjectScores;

  UpdateTrialExamRequest({
    this.name,
    this.examDate,
    this.durationMinutes,
    this.notes,
    this.subjectScores,
  });

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    if (name != null) map['name'] = name;
    if (examDate != null) map['examDate'] = examDate!.toIso8601String();
    if (durationMinutes != null) map['durationMinutes'] = durationMinutes;
    if (notes != null) map['notes'] = notes;
    if (subjectScores != null) {
      map['subjectScores'] = subjectScores!.map((s) => s.toJson()).toList();
    }
    return map;
  }
}

/// Backend TopicScoreDto için model (Yeni eklendi)
class TopicScoreDto {
  final int id;
  final int topicId;
  final String topicName;
  final int correctAnswers;
  final int wrongAnswers;
  final int emptyAnswers;
  final double netScore;

  TopicScoreDto({
    required this.id,
    required this.topicId,
    required this.topicName,
    required this.correctAnswers,
    required this.wrongAnswers,
    required this.emptyAnswers,
    required this.netScore,
  });

  factory TopicScoreDto.fromJson(Map<String, dynamic> json) {
    return TopicScoreDto(
      id: json['id'] ?? 0,
      topicId: json['topicId'] ?? 0,
      topicName: json['topicName'] ?? json['TopicName'] ?? '',
      correctAnswers: json['correctAnswers'] ?? 0,
      wrongAnswers: json['wrongAnswers'] ?? 0,
      emptyAnswers: json['emptyAnswers'] ?? 0,
      netScore: (json['netScore'] ?? 0).toDouble(),
    );
  }
}

/// Backend SubjectScoreDto için model
class SubjectScoreDto {
  final int id;
  final int subjectId;
  final String subjectName;
  final String subjectShortName;
  final int correctAnswers;
  final int wrongAnswers;
  final int emptyAnswers;
  final double netScore;
  final List<TopicScoreDto> topicScores;

  SubjectScoreDto({
    required this.id,
    required this.subjectId,
    required this.subjectName,
    required this.subjectShortName,
    required this.correctAnswers,
    required this.wrongAnswers,
    required this.emptyAnswers,
    required this.netScore,
    required this.topicScores,
  });

  factory SubjectScoreDto.fromJson(Map<String, dynamic> json) {
    return SubjectScoreDto(
      id: json['id'] ?? 0,
      subjectId: json['subjectId'] ?? 0,
      subjectName: json['subjectName'] ?? '',
      subjectShortName: json['subjectShortName'] ?? '',
      correctAnswers: json['correctAnswers'] ?? 0,
      wrongAnswers: json['wrongAnswers'] ?? 0,
      emptyAnswers: json['emptyAnswers'] ?? 0,
      netScore: (json['netScore'] ?? 0).toDouble(),
      topicScores: (json['topicScores'] as List? ?? [])
          .map((t) => TopicScoreDto.fromJson(t))
          .toList(),
    );
  }
}

/// Backend TrialExamDto için model (detaylı)
class TrialExamDto {
  final int id;
  final String name;
  final String examType;
  final DateTime examDate;
  final double totalNet;
  final int? ranking;
  final int? durationMinutes;
  final String? notes;
  final DateTime createdAt;
  final List<SubjectScoreDto> subjectScores;

  TrialExamDto({
    required this.id,
    required this.name,
    required this.examType,
    required this.examDate,
    required this.totalNet,
    this.ranking,
    this.durationMinutes,
    this.notes,
    required this.createdAt,
    required this.subjectScores,
  });

  factory TrialExamDto.fromJson(Map<String, dynamic> json) {
    return TrialExamDto(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      examType: json['examType'] ?? 'TYT',
      examDate: DateTime.parse(json['examDate']),
      totalNet: (json['totalNet'] ?? 0).toDouble(),
      ranking: json['ranking'],
      durationMinutes: json['durationMinutes'],
      notes: json['notes'],
      createdAt: DateTime.parse(json['createdAt']),
      subjectScores: (json['subjectScores'] as List? ?? [])
          .map((s) => SubjectScoreDto.fromJson(s))
          .toList(),
    );
  }
}

/// Backend TrialExamListItemDto için model (liste özeti)
class TrialExamListItemDto {
  final int id;
  final String name;
  final String examType;
  final DateTime examDate;
  final double totalNet;
  final double? netChange;

  TrialExamListItemDto({
    required this.id,
    required this.name,
    required this.examType,
    required this.examDate,
    required this.totalNet,
    this.netChange,
  });

  factory TrialExamListItemDto.fromJson(Map<String, dynamic> json) {
    return TrialExamListItemDto(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      examType: json['examType'] ?? 'TYT',
      examDate: DateTime.parse(json['examDate']),
      totalNet: (json['totalNet'] ?? 0).toDouble(),
      netChange: json['netChange']?.toDouble(),
    );
  }
}

/// Backend TrialExamStatsDto için model
class TrialExamStatsDto {
  final int totalTrials;
  final double averageNet;
  final double highestNet;
  final double? lastChange;
  final DateTime? lastTrialDate;

  TrialExamStatsDto({
    required this.totalTrials,
    required this.averageNet,
    required this.highestNet,
    this.lastChange,
    this.lastTrialDate,
  });

  factory TrialExamStatsDto.fromJson(Map<String, dynamic> json) {
    return TrialExamStatsDto(
      totalTrials: json['totalTrials'] ?? 0,
      averageNet: (json['averageNet'] ?? 0).toDouble(),
      highestNet: (json['highestNet'] ?? 0).toDouble(),
      lastChange: json['lastChange']?.toDouble(),
      lastTrialDate: json['lastTrialDate'] != null
          ? DateTime.parse(json['lastTrialDate'])
          : null,
    );
  }
}

/// Backend TrialExamListResponse için model
class TrialExamListResponse {
  final List<TrialExamListItemDto> trials;
  final TrialExamStatsDto stats;

  TrialExamListResponse({
    required this.trials,
    required this.stats,
  });

  factory TrialExamListResponse.fromJson(Map<String, dynamic> json) {
    return TrialExamListResponse(
      trials: (json['trials'] as List? ?? [])
          .map((t) => TrialExamListItemDto.fromJson(t))
          .toList(),
      stats: TrialExamStatsDto.fromJson(json['stats'] ?? {}),
    );
  }
}

/// Backend SubjectDto için model
class SubjectDto {
  final int id;
  final String name;
  final String shortName;
  final String colorHex;
  final String examType;
  final int maxQuestions;
  final bool isActive;

  SubjectDto({
    required this.id,
    required this.name,
    required this.shortName,
    required this.colorHex,
    required this.examType,
    required this.maxQuestions,
    required this.isActive,
  });

  factory SubjectDto.fromJson(Map<String, dynamic> json) {
    return SubjectDto(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      shortName: json['shortName'] ?? '',
      colorHex: json['colorHex'] ?? '#000000',
      examType: json['examType'] ?? 'TYT',
      maxQuestions: json['maxQuestions'] ?? 40,
      isActive: json['isActive'] ?? true,
    );
  }

  Color get color {
    try {
      return Color(int.parse(colorHex.replaceFirst('#', '0xFF')));
    } catch (e) {
      return Colors.grey;
    }
  }
}

