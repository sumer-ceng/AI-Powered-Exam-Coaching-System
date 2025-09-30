import 'package:flutter/material.dart';
import 'dart:async';
import 'program_provider.dart';

class PomodoroProvider extends ChangeNotifier {
  // Pomodoro ayarları
  static const int _workDuration = 25 * 60; // 25 dakika (saniye)
  static const int _shortBreakDuration = 5 * 60; // 5 dakika
  static const int _longBreakDuration = 15 * 60; // 15 dakika

  // Durum değişkenleri
  Timer? _timer;
  int _remainingTime = _workDuration;
  bool _isRunning = false;
  bool _isPaused = false;
  int _completedSessions = 0;
  PomodoroPhase _currentPhase = PomodoroPhase.work;
  
  // Aktif çalışma bilgileri
  StudySession? _currentStudySession;
  int _currentSessionIndex = -1;
  String _currentDay = '';
  
  // XP ve istatistikler
  int _sessionXP = 0;
  int _totalStudyTime = 0; // dakika
  List<CompletedPomodoro> _completedPomodoros = [];

  // Getters
  int get remainingTime => _remainingTime;
  bool get isRunning => _isRunning;
  bool get isPaused => _isPaused;
  int get completedSessions => _completedSessions;
  PomodoroPhase get currentPhase => _currentPhase;
  StudySession? get currentStudySession => _currentStudySession;
  int get sessionXP => _sessionXP;
  int get totalStudyTime => _totalStudyTime;
  List<CompletedPomodoro> get completedPomodoros => _completedPomodoros;

  // Formatlanmış zaman
  String get formattedTime {
    final minutes = _remainingTime ~/ 60;
    final seconds = _remainingTime % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  // Progress yüzdesi
  double get progress {
    final totalDuration = _getDurationForPhase(_currentPhase);
    return (_remainingTime / totalDuration);
  }

  // Çalışma oturumu başlat
  void startStudySession(StudySession session, int sessionIndex, String day) {
    _currentStudySession = session;
    _currentSessionIndex = sessionIndex;
    _currentDay = day;
    _resetToWorkPhase();
    notifyListeners();
  }

  // Timer başlat
  void startTimer() {
    if (_timer?.isActive == true) return;
    
    _isRunning = true;
    _isPaused = false;
    
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remainingTime > 0) {
        _remainingTime--;
        notifyListeners();
      } else {
        _onPhaseComplete();
      }
    });
    
    notifyListeners();
  }

  // Timer duraklat
  void pauseTimer() {
    _timer?.cancel();
    _isRunning = false;
    _isPaused = true;
    notifyListeners();
  }

  // Timer durdur (reset)
  void stopTimer() {
    _timer?.cancel();
    _isRunning = false;
    _isPaused = false;
    _resetToWorkPhase();
    notifyListeners();
  }

  // Faz tamamlandığında
  void _onPhaseComplete() {
    _timer?.cancel();
    _isRunning = false;

    switch (_currentPhase) {
      case PomodoroPhase.work:
        _completedSessions++;
        _calculateXP();
        
        // Mola fazına geç
        if (_completedSessions % 4 == 0) {
          _currentPhase = PomodoroPhase.longBreak;
          _remainingTime = _longBreakDuration;
        } else {
          _currentPhase = PomodoroPhase.shortBreak;
          _remainingTime = _shortBreakDuration;
        }
        
        // Completed pomodoro kaydet
        if (_currentStudySession != null) {
          _completedPomodoros.add(CompletedPomodoro(
            session: _currentStudySession!,
            completedAt: DateTime.now(),
            xpEarned: _sessionXP,
          ));
          _totalStudyTime += 25; // 25 dakika çalışma
        }
        break;
        
      case PomodoroPhase.shortBreak:
      case PomodoroPhase.longBreak:
        _currentPhase = PomodoroPhase.work;
        _remainingTime = _workDuration;
        _sessionXP = 0; // Yeni oturum için reset
        break;
    }
    
    notifyListeners();
  }

  // XP hesapla
  void _calculateXP() {
    if (_currentStudySession == null) return;
    
    int baseXP = 50; // Temel 25 dakika XP
    
    // Zorluk bonusu
    switch (_currentStudySession!.difficulty) {
      case 'Kolay':
        baseXP += 10;
        break;
      case 'Orta':
        baseXP += 25;
        break;
      case 'Zor':
        baseXP += 50;
        break;
    }
    
    // Ders tipi bonusu
    switch (_currentStudySession!.type) {
      case 'practice':
        baseXP += 20;
        break;
      case 'exam':
        baseXP += 40;
        break;
      case 'theory':
        baseXP += 15;
        break;
      case 'video':
        baseXP += 10;
        break;
    }
    
    // Streak bonusu (consecutive sessions)
    if (_completedSessions > 1) {
      baseXP += (_completedSessions - 1) * 5;
    }
    
    _sessionXP = baseXP;
  }

  // Günün toplam XP'si
  int getTodayTotalXP() {
    final today = DateTime.now();
    return _completedPomodoros
        .where((p) => p.completedAt.day == today.day &&
                     p.completedAt.month == today.month &&
                     p.completedAt.year == today.year)
        .fold(0, (sum, p) => sum + p.xpEarned);
  }

  // Bugün tamamlanan oturumlar
  List<CompletedPomodoro> getTodayCompletedSessions() {
    final today = DateTime.now();
    return _completedPomodoros
        .where((p) => p.completedAt.day == today.day &&
                     p.completedAt.month == today.month &&
                     p.completedAt.year == today.year)
        .toList();
  }

  // Çalışma oturumunu tamamla (ProgramProvider ile entegrasyon)
  void completeCurrentSession(ProgramProvider programProvider) {
    if (_currentStudySession != null && _currentSessionIndex != -1) {
      programProvider.completeSession(_currentDay, _currentSessionIndex);
      
      // Bonus XP - ders tamamlama bonusu
      _sessionXP += 30;
      
      // ProgramProvider'a XP ekle
      programProvider.addXP(_sessionXP);
      
      notifyListeners();
    }
  }

  // Yardımcı metodlar
  void _resetToWorkPhase() {
    _currentPhase = PomodoroPhase.work;
    _remainingTime = _workDuration;
    _sessionXP = 0;
  }

  int _getDurationForPhase(PomodoroPhase phase) {
    switch (phase) {
      case PomodoroPhase.work:
        return _workDuration;
      case PomodoroPhase.shortBreak:
        return _shortBreakDuration;
      case PomodoroPhase.longBreak:
        return _longBreakDuration;
    }
  }

  // Provider'ı temizle
  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  // Mock istatistikler (database olmadığı için)
  Map<String, dynamic> getStatistics() {
    return {
      'totalPomodoros': _completedSessions,
      'totalStudyTime': _totalStudyTime,
      'todayXP': getTodayTotalXP(),
      'todayPomodoros': getTodayCompletedSessions().length,
      'averageXPPerSession': _completedSessions > 0 
          ? (_completedPomodoros.fold(0, (sum, p) => sum + p.xpEarned) / _completedSessions).round()
          : 0,
    };
  }

  // Haftalık istatistikler
  Map<String, int> getWeeklyStats() {
    final now = DateTime.now();
    final weekStart = now.subtract(Duration(days: now.weekday - 1));
    
    Map<String, int> weekStats = {};
    for (int i = 0; i < 7; i++) {
      final day = weekStart.add(Duration(days: i));
      final dayName = ['Pzt', 'Sal', 'Çar', 'Per', 'Cum', 'Cmt', 'Paz'][i];
      
      final dayPomodoros = _completedPomodoros.where((p) =>
          p.completedAt.day == day.day &&
          p.completedAt.month == day.month &&
          p.completedAt.year == day.year).length;
      
      weekStats[dayName] = dayPomodoros;
    }
    
    return weekStats;
  }
}

enum PomodoroPhase {
  work,
  shortBreak,
  longBreak,
}

class CompletedPomodoro {
  final StudySession session;
  final DateTime completedAt;
  final int xpEarned;

  CompletedPomodoro({
    required this.session,
    required this.completedAt,
    required this.xpEarned,
  });
}

extension PomodoroPhaseExtension on PomodoroPhase {
  String get displayName {
    switch (this) {
      case PomodoroPhase.work:
        return 'Çalışma';
      case PomodoroPhase.shortBreak:
        return 'Kısa Mola';
      case PomodoroPhase.longBreak:
        return 'Uzun Mola';
    }
  }

  Color get color {
    switch (this) {
      case PomodoroPhase.work:
        return const Color(0xFF58CC02);
      case PomodoroPhase.shortBreak:
        return const Color(0xFF1CB0F6);
      case PomodoroPhase.longBreak:
        return const Color(0xFFCE82FF);
    }
  }

  IconData get icon {
    switch (this) {
      case PomodoroPhase.work:
        return Icons.school;
      case PomodoroPhase.shortBreak:
        return Icons.coffee;
      case PomodoroPhase.longBreak:
        return Icons.restaurant;
    }
  }
}
