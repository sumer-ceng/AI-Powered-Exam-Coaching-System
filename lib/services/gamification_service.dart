import 'dart:convert';
import '../models/achievement_models.dart';
import '../models/streak_models.dart';
import '../models/leaderboard_models.dart';
import '../models/league_models.dart';
import 'api_service.dart';

class GamificationService {
  final ApiService _apiService;

  // Singleton instance
  static final GamificationService _instance = GamificationService._internal();
  factory GamificationService() => _instance;
  
  GamificationService._internal() : _apiService = ApiService();

  // For testing
  GamificationService.withApiService(ApiService apiService) : _apiService = apiService;

  /// Tüm başarımları getir
  Future<List<AchievementDto>> getAllAchievements() async {
    try {
      final response = await _apiService.get('/api/Achievements');
      
      return _apiService.handleListResponse<AchievementDto>(
        response,
        (data) => AchievementDto.fromJson(data),
      );
    } catch (e) {
      print('GamificationService Error (getAllAchievements): $e');
      rethrow;
    }
  }

  /// Sadece kazanılan başarımları getir
  Future<List<AchievementDto>> getMyAchievements() async {
    try {
      final response = await _apiService.get('/api/Achievements/my-achievements');
      
      return _apiService.handleListResponse<AchievementDto>(
        response,
        (data) => AchievementDto.fromJson(data),
      );
    } catch (e) {
      print('GamificationService Error (getMyAchievements): $e');
      rethrow;
    }
  }

  /// Güncel streak durumunu getir
  Future<CurrentStreakStatusDto> getStreakStatus() async {
    try {
      final response = await _apiService.get('/api/StudyStreaks/status');
      
      return _apiService.handleResponse<CurrentStreakStatusDto>(
        response,
        (data) => CurrentStreakStatusDto.fromJson(data),
      );
    } catch (e) {
      print('GamificationService Error (getStreakStatus): $e');
      rethrow;
    }
  }

  /// Check-in yap (Streak artır)
  Future<CurrentStreakStatusDto> checkIn() async {
    try {
      final response = await _apiService.post('/api/StudyStreaks/check-in', {});
      
      return _apiService.handleResponse<CurrentStreakStatusDto>(
        response,
        (data) => CurrentStreakStatusDto.fromJson(data),
      );
    } catch (e) {
      print('GamificationService Error (checkIn): $e');
      rethrow;
    }
  }

  // --- Leaderboard Methods ---

  Future<LeaderboardResponse> getGlobalLeaderboard() async {
    try {
      final response = await _apiService.get('/api/Leaderboard/global');
      return _apiService.handleResponse<LeaderboardResponse>(
        response,
        (data) => LeaderboardResponse.fromJson(data),
      );
    } catch (e) {
      print('GamificationService Error (getGlobalLeaderboard): $e');
      rethrow;
    }
  }

  Future<LeaderboardResponse> getFriendsLeaderboard() async {
    try {
      final response = await _apiService.get('/api/Leaderboard/friends');
      return _apiService.handleResponse<LeaderboardResponse>(
        response,
        (data) => LeaderboardResponse.fromJson(data),
      );
    } catch (e) {
      print('GamificationService Error (getFriendsLeaderboard): $e');
      rethrow;
    }
  }

  Future<LeaderboardResponse> getWeeklyLeaderboard() async {
    try {
      final response = await _apiService.get('/api/Leaderboard/weekly');
      return _apiService.handleResponse<LeaderboardResponse>(
        response,
        (data) => LeaderboardResponse.fromJson(data),
      );
    } catch (e) {
      print('GamificationService Error (getWeeklyLeaderboard): $e');
      rethrow;
    }
  }

  // --- League Methods ---

  Future<UserLeagueDto> getLeagueStatus() async {
    try {
      final response = await _apiService.get('/api/League');
      return _apiService.handleResponse<UserLeagueDto>(
        response,
        (data) => UserLeagueDto.fromJson(data),
      );
    } catch (e) {
      print('GamificationService Error (getLeagueStatus): $e');
      rethrow;
    }
  }

  Future<void> joinLeague() async {
    try {
      await _apiService.post('/api/League/join', {});
    } catch (e) {
      print('GamificationService Error (joinLeague): $e');
      rethrow;
    }
  }

  Future<List<Map<String, dynamic>>> getLeagueRewards() async {
    try {
      final response = await _apiService.get('/api/League/rewards');
      return _apiService.handleListResponse<Map<String, dynamic>>(
        response,
        (data) => data as Map<String, dynamic>,
      );
    } catch (e) {
      print('GamificationService Error (getLeagueRewards): $e');
      rethrow;
    }
  }
}
