import 'package:flutter/material.dart';

class ProgramProvider extends ChangeNotifier {
  // Mock data - AI API olmadığı için
  final Map<String, List<StudySession>> _weeklyProgram = {
    'Pazartesi': [
      StudySession(
        subject: 'Matematik',
        topic: 'Fonksiyonlar',
        duration: 60,
        type: 'video',
        isCompleted: false,
        difficulty: 'Orta',
      ),
      StudySession(
        subject: 'Türkçe',
        topic: 'Paragraf',
        duration: 45,
        type: 'practice',
        isCompleted: true,
        difficulty: 'Kolay',
      ),
    ],
    'Salı': [
      StudySession(
        subject: 'Fizik',
        topic: 'Hareket',
        duration: 50,
        type: 'theory',
        isCompleted: false,
        difficulty: 'Zor',
      ),
      StudySession(
        subject: 'Kimya',
        topic: 'Asitler ve Bazlar',
        duration: 40,
        type: 'practice',
        isCompleted: false,
        difficulty: 'Orta',
      ),
    ],
    'Çarşamba': [
      StudySession(
        subject: 'Biyoloji',
        topic: 'Hücre',
        duration: 55,
        type: 'video',
        isCompleted: false,
        difficulty: 'Orta',
      ),
      StudySession(
        subject: 'Matematik',
        topic: 'Türev',
        duration: 70,
        type: 'practice',
        isCompleted: false,
        difficulty: 'Zor',
      ),
    ],
    'Perşembe': [
      StudySession(
        subject: 'Tarih',
        topic: 'Osmanlı Devleti',
        duration: 45,
        type: 'reading',
        isCompleted: false,
        difficulty: 'Kolay',
      ),
      StudySession(
        subject: 'Coğrafya',
        topic: 'İklim',
        duration: 35,
        type: 'theory',
        isCompleted: false,
        difficulty: 'Kolay',
      ),
    ],
    'Cuma': [
      StudySession(
        subject: 'Deneme Sınavı',
        topic: 'TYT Deneme',
        duration: 135,
        type: 'exam',
        isCompleted: false,
        difficulty: 'Zor',
      ),
    ],
    'Cumartesi': [
      StudySession(
        subject: 'Matematik',
        topic: 'Tekrar',
        duration: 90,
        type: 'practice',
        isCompleted: false,
        difficulty: 'Orta',
      ),
      StudySession(
        subject: 'Fen Bilimleri',
        topic: 'Genel Tekrar',
        duration: 60,
        type: 'practice',
        isCompleted: false,
        difficulty: 'Orta',
      ),
    ],
    'Pazar': [
      StudySession(
        subject: 'Dinlenme',
        topic: 'Serbest Zaman',
        duration: 30,
        type: 'rest',
        isCompleted: false,
        difficulty: 'Kolay',
      ),
    ],
  };

  String get todayName {
    final weekdays = ['Pazartesi', 'Salı', 'Çarşamba', 'Perşembe', 'Cuma', 'Cumartesi', 'Pazar'];
    final today = DateTime.now().weekday;
    return weekdays[today - 1];
  }

  List<StudySession> get todaysSessions {
    return _weeklyProgram[todayName] ?? [];
  }

  List<StudySession> get completedTodaySessions {
    return todaysSessions.where((session) => session.isCompleted).toList();
  }

  List<StudySession> get pendingTodaySessions {
    return todaysSessions.where((session) => !session.isCompleted).toList();
  }

  double get todayProgress {
    if (todaysSessions.isEmpty) return 0.0;
    return completedTodaySessions.length / todaysSessions.length;
  }

  int get totalTodayMinutes {
    return todaysSessions.fold(0, (sum, session) => sum + session.duration);
  }

  int get completedTodayMinutes {
    return completedTodaySessions.fold(0, (sum, session) => sum + session.duration);
  }

  // Haftalık program için
  List<StudySession> getSessionsForDay(String day) {
    return _weeklyProgram[day] ?? [];
  }

  // Oturum tamamla
  void completeSession(String day, int sessionIndex) {
    if (_weeklyProgram[day] != null && sessionIndex < _weeklyProgram[day]!.length) {
      _weeklyProgram[day]![sessionIndex].isCompleted = true;
      notifyListeners();
    }
  }

  // Bugünkü oturum tamamla
  void completeTodaySession(int sessionIndex) {
    completeSession(todayName, sessionIndex);
  }

  // Günlük streak bilgisi
  int get currentStreak {
    // Mock data - gerçekte veritabanından gelecek
    return 7;
  }

  // XP bilgisi (Pomodoro'dan güncellenecek)
  int _totalXP = 3850;
  int get totalXP => _totalXP;
  
  void addXP(int xp) {
    _totalXP += xp;
    notifyListeners();
  }

  // Haftalık gelişim
  Map<String, double> get weeklyProgress {
    Map<String, double> progress = {};
    _weeklyProgram.forEach((day, sessions) {
      if (sessions.isNotEmpty) {
        final completed = sessions.where((s) => s.isCompleted).length;
        progress[day] = completed / sessions.length;
      } else {
        progress[day] = 0.0;
      }
    });
    return progress;
  }

  // Öncelikli konular (AI önerisine göre)
  List<String> get priorityTopics {
    return [
      'Fonksiyonlar - Matematik',
      'Paragraf - Türkçe', 
      'Hareket - Fizik',
    ];
  }

  // Bugün için öneriler
  List<StudyRecommendation> get todayRecommendations {
    return [
      StudyRecommendation(
        title: 'Matematik çalışması',
        description: 'Bugünkü fonksiyonlar konusunu tamamla',
        estimatedTime: 60,
        priority: 'Yüksek',
        subject: 'Matematik',
      ),
      StudyRecommendation(
        title: 'Deneme analizi',
        description: 'Geçen haftaki deneme hatalarını incele',
        estimatedTime: 30,
        priority: 'Orta',
        subject: 'Genel',
      ),
    ];
  }
}

class StudySession {
  final String subject;
  final String topic;
  final int duration; // dakika
  final String type; // video, practice, theory, exam, reading, rest
  bool isCompleted;
  final String difficulty;

  StudySession({
    required this.subject,
    required this.topic,
    required this.duration,
    required this.type,
    required this.isCompleted,
    required this.difficulty,
  });

  IconData get icon {
    switch (type) {
      case 'video':
        return Icons.play_circle_fill;
      case 'practice':
        return Icons.edit_note;
      case 'theory':
        return Icons.menu_book;
      case 'exam':
        return Icons.quiz;
      case 'reading':
        return Icons.book;
      case 'rest':
        return Icons.self_improvement;
      default:
        return Icons.school;
    }
  }

  Color get color {
    switch (subject) {
      case 'Matematik':
        return const Color(0xFF58CC02);
      case 'Türkçe':
        return const Color(0xFF1CB0F6);
      case 'Fizik':
        return const Color(0xFFFF9600);
      case 'Kimya':
        return const Color(0xFFCE82FF);
      case 'Biyoloji':
        return const Color(0xFF4CAF50);
      case 'Tarih':
        return const Color(0xFF8D6E63);
      case 'Coğrafya':
        return const Color(0xFF26A69A);
      case 'Deneme Sınavı':
        return const Color(0xFFE91E63);
      case 'Fen Bilimleri':
        return const Color(0xFF2196F3);
      case 'Dinlenme':
        return const Color(0xFF9E9E9E);
      default:
        return const Color(0xFF666666);
    }
  }
}

class StudyRecommendation {
  final String title;
  final String description;
  final int estimatedTime;
  final String priority;
  final String subject;

  StudyRecommendation({
    required this.title,
    required this.description,
    required this.estimatedTime,
    required this.priority,
    required this.subject,
  });

  Color get priorityColor {
    switch (priority) {
      case 'Yüksek':
        return Colors.red;
      case 'Orta':
        return Colors.orange;
      case 'Düşük':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }
}
