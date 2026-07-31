import 'dart:convert';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/api_service.dart';
import '../models/pomodoro_models.dart';
import '../models/trial_exam_models.dart';

class PomodoroProvider extends ChangeNotifier {
  final ApiService _apiService = ApiService();
  
  // Timer state (local)
  Timer? _timer;
  int _remainingTime = 25 * 60;
  int _plannedDurationSeconds = 25 * 60; // Tracks the ACTUAL planned duration (not always 25 min)
  bool _isRunning = false;
  bool _isPaused = false;
  PomodoroPhase _currentPhase = PomodoroPhase.work;
  
  // API data
  PomodoroSessionDto? _activeSession;
  List<PomodoroSessionDto> _history = [];
  PomodoroStatsDto? _stats;
  List<DailyScheduleDto> _weeklySchedule = [];
  List<StudyScheduleDto> _todaySchedule = [];
  List<SubjectDto> _subjects = [];
  
  // State
  bool _isLoading = false;
  String? _error;
  int _localCompletedSessions = 0;

  // Getters
  int get remainingTime => _remainingTime;
  bool get isRunning => _isRunning;
  bool get isPaused => _isPaused;
  PomodoroPhase get currentPhase => _currentPhase;
  PomodoroSessionDto? get activeSession => _activeSession;
  List<PomodoroSessionDto> get history => _history;
  PomodoroStatsDto? get stats => _stats;
  List<DailyScheduleDto> get weeklySchedule => _weeklySchedule;
  List<StudyScheduleDto> get todaySchedule => _todaySchedule;
  List<SubjectDto> get subjects => _subjects;
  bool get isLoading => _isLoading;
  String? get error => _error;
  int get completedSessions => _stats?.completedSessions ?? _localCompletedSessions;
  /// True if there is an ongoing (running or paused) pomodoro session
  bool get hasActiveOrPausedSession => _isRunning || _isPaused;

  String get formattedTime {
    final minutes = _remainingTime ~/ 60;
    final seconds = _remainingTime % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  double get progress {
    // Use the actual planned duration, not the default 25-min phase duration
    if (_plannedDurationSeconds <= 0) return 1.0;
    return (_remainingTime / _plannedDurationSeconds).clamp(0.0, 1.0);
  }

  /// Pomodoro oturumu başlat (API)
  Future<PomodoroSessionDto?> startPomodoro(StartPomodoroRequest request) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    
    try {
      final response = await _apiService.post(
        '/api/Pomodoro/start',
        request.toJson(),
      );
      
      if (_apiService.isSuccess(response)) {
        final data = jsonDecode(response.body);
        _activeSession = PomodoroSessionDto.fromJson(data);
        
        // Set timer duration — store the actual planned duration
        _plannedDurationSeconds = request.plannedDurationMinutes * 60;
        _remainingTime = _plannedDurationSeconds;
        _currentPhase = _getPhaseFromSessionType(request.sessionType);
        
        // Start the local timer
        startTimer();
        
        return _activeSession;
      } else {
        final errorData = jsonDecode(response.body);
        _error = errorData['message'] ?? 'Pomodoro başlatılamadı';
      }
    } catch (e) {
      _error = 'Bağlantı hatası: ${e.toString()}';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
    return null;
  }

  /// Pomodoro oturumu tamamla (API)
  Future<PomodoroSessionDto?> completePomodoro({CompletePomodoroRequest? request}) async {
    if (_activeSession == null) return null;
    
    _isLoading = true;
    _error = null;
    notifyListeners();
    
    try {
      final response = await _apiService.post(
        '/api/Pomodoro/${_activeSession!.id}/complete',
        request?.toJson() ?? {},
      );
      
      if (_apiService.isSuccess(response)) {
        final data = jsonDecode(response.body);
        final completedSession = PomodoroSessionDto.fromJson(data);
        
        _timer?.cancel();
        _isRunning = false;
        _localCompletedSessions++;
        
        // Move to break phase
        if (_currentPhase == PomodoroPhase.work) {
          if (_localCompletedSessions % 4 == 0) {
            _currentPhase = PomodoroPhase.longBreak;
            _remainingTime = 15 * 60;
          } else {
            _currentPhase = PomodoroPhase.shortBreak;
            _remainingTime = 5 * 60;
          }
        } else {
          _currentPhase = PomodoroPhase.work;
          _remainingTime = 25 * 60;
        }
        
        _activeSession = null;
        
        // Refresh stats
        await loadStats();
        
        return completedSession;
      } else {
        final errorData = jsonDecode(response.body);
        _error = errorData['message'] ?? 'Pomodoro tamamlanamadı';
      }
    } catch (e) {
      _error = 'Bağlantı hatası: ${e.toString()}';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
    return null;
  }

  /// Pomodoro oturumu iptal et (API)
  Future<bool> cancelPomodoro() async {
    if (_activeSession == null) {
      stopTimer();
      return true;
    }
    
    _isLoading = true;
    _error = null;
    notifyListeners();
    
    try {
      final response = await _apiService.post(
        '/api/Pomodoro/${_activeSession!.id}/cancel',
        {},
      );
      
      if (_apiService.isSuccess(response)) {
        _timer?.cancel();
        _isRunning = false;
        _isPaused = false;
        _activeSession = null;
        _resetToWorkPhase();
        notifyListeners();
        return true;
      } else {
        final errorData = jsonDecode(response.body);
        _error = errorData['message'] ?? 'Pomodoro iptal edilemedi';
      }
    } catch (e) {
      _error = 'Bağlantı hatası: ${e.toString()}';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
    return false;
  }

  /// Aktif oturumu getir (API)
  Future<PomodoroSessionDto?> getActivePomodoro() async {
    try {
      final response = await _apiService.get('/api/Pomodoro/active');
      
      if (_apiService.isSuccess(response)) {
        final data = jsonDecode(response.body);
        if (data['session'] != null) {
          _activeSession = PomodoroSessionDto.fromJson(data['session']);
          
          // Calculate remaining time
          final elapsed = DateTime.now().difference(_activeSession!.startTime);
          final totalSeconds = _activeSession!.plannedDurationMinutes * 60;
          _remainingTime = totalSeconds - elapsed.inSeconds;
          if (_remainingTime < 0) _remainingTime = 0;
          
          _currentPhase = _getPhaseFromSessionType(_activeSession!.sessionType);
          
          return _activeSession;
        }
      }
    } catch (e) {
      print('Aktif oturum alınamadı: $e');
    }
    return null;
  }

  /// Pomodoro geçmişi (API)
  Future<void> loadHistory({int? subjectId, int limit = 50}) async {
    _isLoading = true;
    notifyListeners();
    
    try {
      final queryParams = <String, String>{'limit': limit.toString()};
      if (subjectId != null) queryParams['subjectId'] = subjectId.toString();
      
      final response = await _apiService.get(
        '/api/Pomodoro/history',
        queryParams: queryParams,
      );
      
      if (_apiService.isSuccess(response)) {
        final data = jsonDecode(response.body) as List;
        _history = data.map((h) => PomodoroSessionDto.fromJson(h)).toList();
      }
    } catch (e) {
      _error = 'Geçmiş yüklenemedi: ${e.toString()}';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Pomodoro istatistikleri (API)
  Future<void> loadStats() async {
    try {
      final response = await _apiService.get('/api/Pomodoro/stats');
      
      if (_apiService.isSuccess(response)) {
        final data = jsonDecode(response.body);
        _stats = PomodoroStatsDto.fromJson(data);
        notifyListeners();
      }
    } catch (e) {
      print('İstatistikler yüklenemedi: $e');
    }
  }

  /// Haftalık program (API)
  Future<void> loadWeeklySchedule() async {
    try {
      final response = await _apiService.get('/api/Pomodoro/schedule/weekly');
      
      if (_apiService.isSuccess(response)) {
        final data = jsonDecode(response.body) as List;
        _weeklySchedule = data.map((d) => DailyScheduleDto.fromJson(d)).toList();
        notifyListeners();
      }
    } catch (e) {
      print('Haftalık program yüklenemedi: $e');
    }
  }

  /// Bugünün programı (API)
  Future<void> loadTodaySchedule() async {
    try {
      final response = await _apiService.get('/api/Pomodoro/schedule/today');
      
      if (_apiService.isSuccess(response)) {
        final decoded = jsonDecode(response.body);
        if (decoded is List) {
          _todaySchedule = decoded.map((s) => StudyScheduleDto.fromJson(s)).toList();
        } else if (decoded is Map && decoded.containsKey('schedules')) {
          final List schedulesData = decoded['schedules'] as List;
          _todaySchedule = schedulesData.map((s) => StudyScheduleDto.fromJson(s as Map<String, dynamic>)).toList();
        }
        notifyListeners();
      }
    } catch (e) {
      print('Bugünün programı yüklenemedi: $e');
    }
  }

  /// Ders programı ekle (API)
  Future<StudyScheduleDto?> createSchedule(CreateScheduleRequest request) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    
    try {
      var response = await _apiService.post(
        '/api/Pomodoro/schedule',
        request.toJson(),
      );

      // Backend compatibility: some deployments use StudySchedule controller.
      if (response.statusCode == 404) {
        response = await _apiService.post(
          '/api/StudySchedule',
          request.toJson(),
        );
      }
      
      if (_apiService.isSuccess(response)) {
        final data = jsonDecode(response.body);
        final newSchedule = StudyScheduleDto.fromJson(data);
        
        await loadWeeklySchedule();
        await loadTodaySchedule();
        
        return newSchedule;
      } else {
        final errorData = jsonDecode(response.body);
        _error = errorData['message'] ?? 'Program eklenemedi';
      }
    } catch (e) {
      _error = 'Bağlantı hatası: ${e.toString()}';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
    return null;
  }

  /// Ders programı güncelle (API)
  Future<StudyScheduleDto?> updateSchedule(int scheduleId, UpdateScheduleRequest request) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    
    try {
      final response = await _apiService.put(
        '/api/Pomodoro/schedule/$scheduleId',
        request.toJson(),
      );
      
      if (_apiService.isSuccess(response)) {
        final data = jsonDecode(response.body);
        final updatedSchedule = StudyScheduleDto.fromJson(data);
        
        await loadWeeklySchedule();
        await loadTodaySchedule();
        
        return updatedSchedule;
      } else {
        final errorData = jsonDecode(response.body);
        _error = errorData['message'] ?? 'Program güncellenemedi';
      }
    } catch (e) {
      _error = 'Bağlantı hatası: ${e.toString()}';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
    return null;
  }

  /// Ders programı sil (API)
  Future<bool> deleteSchedule(int scheduleId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    
    try {
      final response = await _apiService.delete('/api/Pomodoro/schedule/$scheduleId');
      
      if (_apiService.isSuccess(response)) {
        await loadWeeklySchedule();
        await loadTodaySchedule();
        return true;
      } else {
        final errorData = jsonDecode(response.body);
        _error = errorData['message'] ?? 'Program silinemedi';
      }
    } catch (e) {
      _error = 'Bağlantı hatası: ${e.toString()}';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
    return false;
  }

  // Local timer methods
  void startTimer() {
    if (_timer?.isActive == true) return;
    
    _isRunning = true;
    _isPaused = false;
    HapticFeedback.mediumImpact();
    
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remainingTime > 0) {
        _remainingTime--;
        notifyListeners();
      } else {
        _onTimerComplete();
      }
    });
    
    notifyListeners();
  }

  void pauseTimer() {
    _timer?.cancel();
    _isRunning = false;
    _isPaused = true;
    HapticFeedback.lightImpact();
    notifyListeners();
  }

  void stopTimer() {
    _timer?.cancel();
    _isRunning = false;
    _isPaused = false;
    HapticFeedback.heavyImpact();
    // Restore to the planned duration (not hardcoded 25 min)
    _remainingTime = _plannedDurationSeconds;
    notifyListeners();
  }

  void _onTimerComplete() {
    _timer?.cancel();
    _isRunning = false;
    
    // Haptic feedback alert
    HapticFeedback.vibrate();
    Future.delayed(const Duration(milliseconds: 300), () => HapticFeedback.vibrate());
    
    // Auto-complete the session if there's an active one
    if (_activeSession != null) {
      completePomodoro();
    } else {
      // Local only completion
      _localCompletedSessions++;
      
      if (_currentPhase == PomodoroPhase.work) {
        if (_localCompletedSessions % 4 == 0) {
          _currentPhase = PomodoroPhase.longBreak;
          _remainingTime = 15 * 60;
        } else {
          _currentPhase = PomodoroPhase.shortBreak;
          _remainingTime = 5 * 60;
        }
      } else {
        _currentPhase = PomodoroPhase.work;
        _remainingTime = 25 * 60;
      }
    }
    
    notifyListeners();
  }

  void _resetToWorkPhase() {
    _currentPhase = PomodoroPhase.work;
    _plannedDurationSeconds = 25 * 60;
    _remainingTime = _plannedDurationSeconds;
  }

  int _getDurationForPhase(PomodoroPhase phase) {
    switch (phase) {
      case PomodoroPhase.work:
        return 25 * 60;
      case PomodoroPhase.shortBreak:
        return 5 * 60;
      case PomodoroPhase.longBreak:
        return 15 * 60;
    }
  }

  PomodoroPhase _getPhaseFromSessionType(String sessionType) {
    switch (sessionType) {
      case 'SHORT_BREAK':
        return PomodoroPhase.shortBreak;
      case 'LONG_BREAK':
        return PomodoroPhase.longBreak;
      default:
        return PomodoroPhase.work;
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  // ============================================
  // Backward compatibility methods for screens
  // ============================================
  
  // For ProgramProvider's StudySession support
  StudySessionCompat? _currentStudySession;
  int _currentSessionIndex = -1;
  String _currentDay = '';
  int _sessionXP = 0;

  StudySessionCompat? get currentStudySession => _currentStudySession;
  int get sessionXP => _sessionXP;

  /// Dersleri yükle (API)
  Future<void> loadSubjects() async {
    try {
      final response = await _apiService.get('/api/Subject');
      if (_apiService.isSuccess(response)) {
        final data = jsonDecode(response.body) as List;
        _subjects = data.map((s) => SubjectDto.fromJson(s)).toList();
        notifyListeners();
      }
    } catch (e) {
      print('Dersler yüklenemedi: $e');
    }
  }

  /// Serbest/Manuel Pomodoro oturumu başlat
  Future<PomodoroSessionDto?> startManualSession({
    required int? subjectId,
    required int durationMinutes,
    required String notes,
  }) async {
    HapticFeedback.mediumImpact();
    
    final request = StartPomodoroRequest(
      subjectId: subjectId,
      plannedDurationMinutes: durationMinutes,
      sessionType: 'STUDY',
      notes: notes.isNotEmpty ? notes : null,
    );
    
    return startPomodoro(request);
  }

  /// Erken Tamamlama (Kullanıcı durdurduğunda eldeki süreyi kaydetmek için)
  Future<PomodoroSessionDto?> completeEarly() async {
    if (_activeSession == null) return null;
    final elapsedSeconds = _plannedDurationSeconds - _remainingTime;
    final elapsedMinutes = (elapsedSeconds ~/ 60).clamp(1, _plannedDurationSeconds ~/ 60);
    
    HapticFeedback.mediumImpact();
    return completePomodoro(
      request: CompletePomodoroRequest(
        actualDurationMinutes: elapsedMinutes,
        notes: _activeSession!.notes != null 
            ? '${_activeSession!.notes} (Erken tamamlandı)' 
            : 'Erken tamamlandı.',
      ),
    );
  }

  Future<void> startStudySession(dynamic session, int sessionIndex, String day) async {
    if (session is StudySessionCompat) {
      _currentStudySession = session;
    } else {
      // Convert from ProgramProvider's StudySession
      _currentStudySession = StudySessionCompat(
        subject: session.subject ?? 'Ders',
        topic: session.topic ?? '',
        duration: session.duration ?? 25,
        difficulty: session.difficulty ?? 'Orta',
        type: session.type ?? 'theory',
      );
    }
    _currentSessionIndex = sessionIndex;
    _currentDay = day;
    // Use the session's own duration instead of defaulting to 25
    final durationMin = _currentStudySession?.duration ?? 25;
    _plannedDurationSeconds = durationMin * 60;
    _currentPhase = PomodoroPhase.work;
    _remainingTime = _plannedDurationSeconds;
    notifyListeners();

    HapticFeedback.lightImpact();

    // Auto-create backend session if subject matching is found
    try {
      if (_subjects.isEmpty) {
        await loadSubjects();
      }
      
      final matchingSubject = _subjects.firstWhere(
        (s) => s.name.toLowerCase() == _currentStudySession!.subject.toLowerCase() ||
               s.shortName.toLowerCase() == _currentStudySession!.subject.toLowerCase(),
        orElse: () => SubjectDto(
          id: -1,
          name: '',
          shortName: '',
          colorHex: '',
          examType: '',
          maxQuestions: 0,
          isActive: false,
        ),
      );

      if (matchingSubject.id != -1) {
        await startPomodoro(StartPomodoroRequest(
          subjectId: matchingSubject.id,
          plannedDurationMinutes: durationMin,
          sessionType: 'STUDY',
          notes: _currentStudySession!.topic.isNotEmpty ? _currentStudySession!.topic : null,
        ));
      }
    } catch (e) {
      print('startStudySession auto-backend session error: $e');
    }
  }

  Map<String, dynamic> getStatistics() {
    return {
      'totalPomodoros': _stats?.completedSessions ?? _localCompletedSessions,
      'totalStudyTime': _stats?.totalMinutesStudied ?? (_localCompletedSessions * 25),
      'todayXP': _stats?.totalXpEarned ?? 0,
      'todayPomodoros': _stats?.todaySessions ?? 0,
      'averageXPPerSession': _stats != null && _stats!.completedSessions > 0
          ? (_stats!.totalXpEarned / _stats!.completedSessions).round()
          : 0,
    };
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}

// Backward compatibility class for StudySession
class StudySessionCompat {
  final String subject;
  final String topic;
  final int duration;
  final String difficulty;
  final String type;

  StudySessionCompat({
    required this.subject,
    required this.topic,
    required this.duration,
    required this.difficulty,
    required this.type,
  });
}

enum PomodoroPhase {
  work,
  shortBreak,
  longBreak,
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

  String get sessionType {
    switch (this) {
      case PomodoroPhase.work:
        return 'STUDY';
      case PomodoroPhase.shortBreak:
        return 'SHORT_BREAK';
      case PomodoroPhase.longBreak:
        return 'LONG_BREAK';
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
