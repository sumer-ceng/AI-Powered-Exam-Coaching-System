import 'package:flutter/material.dart';
import '../services/study_program_service.dart';
import '../models/study_schedule_model.dart';
import '../services/api_service.dart'; // Make sure ApiService is available if needed for manual token checks

class ProgramProvider extends ChangeNotifier {
  final StudyProgramService _programService = StudyProgramService();
  bool _isLoading = false;
  bool get isLoading => _isLoading;

  Map<String, List<StudySession>> _weeklyProgram = {
    'Pazartesi': [],
    'Salı': [],
    'Çarşamba': [],
    'Perşembe': [],
    'Cuma': [],
    'Cumartesi': [],
    'Pazar': [],
  };

  // Yeni metod: Backend'den aktif programı çeker ve state'i günceller
  Future<void> fetchActiveSchedule() async {
    _isLoading = true;
    notifyListeners();

    try {
      final List<StudySchedule> schedules = await _programService.getActiveSchedule();
      
      // Temizle
      _weeklyProgram = {
        'Pazartesi': [],
        'Salı': [],
        'Çarşamba': [],
        'Perşembe': [],
        'Cuma': [],
        'Cumartesi': [],
        'Pazar': [],
      };

      for (var schedule in schedules) {
        final session = StudySession(
          subject: schedule.subjectName,
          topic: schedule.topic ?? schedule.subjectShortName,
          duration: schedule.durationMinutes,
          type: _determineType(schedule.subjectName), // Basit bir kural
          isCompleted: false, // Backend'de tamamlama flag'i varsa eklenebilir
          difficulty: 'Orta', 
        );
        
        // Backend'den 0-Pazar, 1-Pazartesi dönüyor olabilir, veya String olarak dönüyor.
        // Bizim DayName property'miz "Pazartesi" şeklinde düzgün gelmeli. 
        // Ancak Culture farkı vs nedeniyle maplerken güvenli bir yöntem:
        final List<String> weekdays = ['Pazar', 'Pazartesi', 'Salı', 'Çarşamba', 'Perşembe', 'Cuma', 'Cumartesi'];
        
        // Backend dayOfWeek 0=Pazar, 1=Pazartesi, ..., 6=Cumartesi
        final dayStr = weekdays[schedule.dayOfWeek];

        if (_weeklyProgram.containsKey(dayStr)) {
            _weeklyProgram[dayStr]!.add(session);
        }
      }
    } catch (e) {
      print('Program çekilirken hata: $e');
      // Uygulama çökmüyor, liste boş kalacak. Veya toast mesaj eklenebilir (UI tarafında).
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  String _determineType(String subject) {
    if (subject.toLowerCase().contains("matematik") || subject.toLowerCase().contains("fizik")) return 'practice';
    if (subject.toLowerCase().contains("türkçe") || subject.toLowerCase().contains("tarih")) return 'theory';
    return 'video';
  }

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

  // Not: XP ve streak artık LeaderboardProvider'dan çekilecek
  // Bu getter'lar geriye uyumluluk için korunuyor ama kullanılmamalı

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

  // Öncelikli konular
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