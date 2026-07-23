import '../models/pomodoro_models.dart';
import 'api_service.dart';

class PomodoroService {
  final ApiService _apiService;

  // Singleton instance
  static final PomodoroService _instance = PomodoroService._internal();
  factory PomodoroService() => _instance;
  
  PomodoroService._internal() : _apiService = ApiService();

  // For testing
  PomodoroService.withApiService(ApiService apiService) : _apiService = apiService;

  /// Start a new Pomodoro session
  Future<PomodoroSessionDto> startSession(StartPomodoroRequest request) async {
    try {
      final response = await _apiService.post('/api/Pomodoro/start', request.toJson());
      return _apiService.handleResponse<PomodoroSessionDto>(
        response,
        (data) => PomodoroSessionDto.fromJson(data),
      );
    } catch (e) {
      print('PomodoroService Error (startSession): $e');
      rethrow;
    }
  }

  /// Complete an active Pomodoro session
  Future<PomodoroSessionDto> completeSession(int sessionId, CompletePomodoroRequest request) async {
    try {
      final response = await _apiService.post('/api/Pomodoro/$sessionId/complete', request.toJson());
      return _apiService.handleResponse<PomodoroSessionDto>(
        response,
        (data) => PomodoroSessionDto.fromJson(data),
      );
    } catch (e) {
      print('PomodoroService Error (completeSession): $e');
      rethrow;
    }
  }

  /// Cancel an active Pomodoro session
  Future<void> cancelSession(int sessionId) async {
    try {
      await _apiService.post('/api/Pomodoro/$sessionId/cancel', {});
    } catch (e) {
      print('PomodoroService Error (cancelSession): $e');
      rethrow;
    }
  }

  /// Get the currently active Pomodoro session (if any)
  Future<PomodoroSessionDto?> getActiveSession() async {
    try {
      final response = await _apiService.get('/api/Pomodoro/active');
      // If 204 No Content or similar, it might not return data.
      if (response.statusCode == 204 || response.body.isEmpty) {
        return null;
      }
      return _apiService.handleResponse<PomodoroSessionDto>(
        response,
        (data) => PomodoroSessionDto.fromJson(data),
      );
    } catch (e) {
      print('PomodoroService Error (getActiveSession): $e');
      return null; // Might be better to handle gracefully if no active session
    }
  }

  /// Get session history
  Future<List<PomodoroSessionDto>> getHistory() async {
    try {
      final response = await _apiService.get('/api/Pomodoro/history');
      return _apiService.handleListResponse<PomodoroSessionDto>(
        response,
        (data) => PomodoroSessionDto.fromJson(data),
      );
    } catch (e) {
      print('PomodoroService Error (getHistory): $e');
      rethrow;
    }
  }

  /// Get Pomodoro statistics
  Future<PomodoroStatsDto> getStats() async {
    try {
      final response = await _apiService.get('/api/Pomodoro/stats');
      return _apiService.handleResponse<PomodoroStatsDto>(
        response,
        (data) => PomodoroStatsDto.fromJson(data),
      );
    } catch (e) {
      print('PomodoroService Error (getStats): $e');
      rethrow;
    }
  }
}
