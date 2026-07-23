import 'dart:convert';
import 'package:flutter/foundation.dart';
import '../services/api_service.dart';
import '../models/leaderboard_models.dart';
import '../models/league_models.dart';

class LeaderboardProvider extends ChangeNotifier {
  final ApiService _apiService = ApiService();
  
  // Leaderboard data (eski sistem)
  LeaderboardResponse? _generalLeaderboard;
  LeaderboardResponse? _schoolLeaderboard;
  LeaderboardResponse? _gradeLeaderboard;
  AllLeaguesResponse? _allLeagues;
  
  // Yeni Lig Sistemi
  List<LeagueDto> _leagues = [];
  UserLeagueDto? _userLeague;
  List<UserLeagueHistoryDto> _leagueHistory = [];
  LeagueLeaderboardDto? _leagueLeaderboard;
  AllLeaguesOverviewDto? _leaguesOverview;
  int? _selectedLeagueId;
  
  // XP data
  List<XpTransactionDto> _xpHistory = [];
  UserXpSummaryDto? _xpSummary;
  
  // State
  bool _isLoading = false;
  String? _error;

  // Getters (eski sistem)
  LeaderboardResponse? get generalLeaderboard => _generalLeaderboard;
  LeaderboardResponse? get schoolLeaderboard => _schoolLeaderboard;
  LeaderboardResponse? get gradeLeaderboard => _gradeLeaderboard;
  AllLeaguesResponse? get allLeagues => _allLeagues;
  List<XpTransactionDto> get xpHistory => _xpHistory;
  UserXpSummaryDto? get xpSummary => _xpSummary;
  bool get isLoading => _isLoading;
  String? get error => _error;
  
  // Getters (yeni lig sistemi)
  List<LeagueDto> get leagues => _leagues;
  UserLeagueDto? get userLeague => _userLeague;
  List<UserLeagueHistoryDto> get leagueHistory => _leagueHistory;
  LeagueLeaderboardDto? get leagueLeaderboard => _leagueLeaderboard;
  AllLeaguesOverviewDto? get leaguesOverview => _leaguesOverview;
  int? get selectedLeagueId => _selectedLeagueId;

  /// Genel sıralama (herkese açık)
  Future<void> loadGeneralLeaderboard({int limit = 100}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    
    try {
      final response = await _apiService.get(
        '/api/Leaderboard',
        queryParams: {'limit': limit.toString()},
      );
      
      if (_apiService.isSuccess(response)) {
        final data = jsonDecode(response.body);
        _generalLeaderboard = LeaderboardResponse.fromJson(data);
      } else {
        _error = 'Sıralama yüklenemedi';
      }
    } catch (e) {
      _error = 'Bağlantı hatası: ${e.toString()}';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Okul ligi sıralaması (giriş gerekli)
  Future<void> loadSchoolLeaderboard({int limit = 100}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    
    try {
      final response = await _apiService.get(
        '/api/Leaderboard/school',
        queryParams: {'limit': limit.toString()},
      );
      
      if (_apiService.isSuccess(response)) {
        final data = jsonDecode(response.body);
        _schoolLeaderboard = LeaderboardResponse.fromJson(data);
      } else {
        final errorData = jsonDecode(response.body);
        _error = errorData['message'] ?? 'Okul sıralaması yüklenemedi';
      }
    } catch (e) {
      _error = 'Bağlantı hatası: ${e.toString()}';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Sınıf ligi sıralaması (giriş gerekli)
  Future<void> loadGradeLeaderboard({int limit = 100}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    
    try {
      final response = await _apiService.get(
        '/api/Leaderboard/grade',
        queryParams: {'limit': limit.toString()},
      );
      
      if (_apiService.isSuccess(response)) {
        final data = jsonDecode(response.body);
        _gradeLeaderboard = LeaderboardResponse.fromJson(data);
      } else {
        final errorData = jsonDecode(response.body);
        _error = errorData['message'] ?? 'Sınıf sıralaması yüklenemedi';
      }
    } catch (e) {
      _error = 'Bağlantı hatası: ${e.toString()}';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Tüm ligleri tek seferde yükle (giriş gerekli)
  Future<void> loadAllLeagues({int limit = 50}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    
    try {
      final response = await _apiService.get(
        '/api/Leaderboard/all',
        queryParams: {'limit': limit.toString()},
      );
      
      if (_apiService.isSuccess(response)) {
        final data = jsonDecode(response.body);
        _allLeagues = AllLeaguesResponse.fromJson(data);
        
        // Also update individual leaderboards
        _generalLeaderboard = _allLeagues!.general;
        _schoolLeaderboard = _allLeagues!.school;
        _gradeLeaderboard = _allLeagues!.grade;
      } else {
        final errorData = jsonDecode(response.body);
        _error = errorData['message'] ?? 'Ligler yüklenemedi';
      }
    } catch (e) {
      _error = 'Bağlantı hatası: ${e.toString()}';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// XP geçmişi (giriş gerekli)
  Future<void> loadXpHistory({int limit = 50}) async {
    _isLoading = true;
    notifyListeners();
    
    try {
      final response = await _apiService.get(
        '/api/Leaderboard/xp/history',
        queryParams: {'limit': limit.toString()},
      );
      
      if (_apiService.isSuccess(response)) {
        final dynamic data = jsonDecode(response.body);
        if (data is List) {
          _xpHistory = data.map((x) => XpTransactionDto.fromJson(x)).toList();
        }
      }
    } catch (e) {
      print('XP geçmişi yüklenemedi: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// XP özeti (giriş gerekli)
  Future<void> loadXpSummary() async {
    _isLoading = true;
    notifyListeners();
    
    try {
      final response = await _apiService.get('/api/Leaderboard/xp/summary');
      
      if (_apiService.isSuccess(response)) {
        final dynamic data = jsonDecode(response.body);
        if (data is Map<String, dynamic>) {
          _xpSummary = UserXpSummaryDto.fromJson(data);
        }
      }
    } catch (e) {
      print('XP özeti yüklenemedi: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Tüm verileri yükle (eski sistem)
  Future<void> loadAll() async {
    await Future.wait([
      loadAllLeagues(),
      loadXpSummary(),
      loadXpHistory(),
    ]);
  }

  /// Kullanıcının sıralaması
  int? get userGeneralRank => _xpSummary?.generalRank.rank;
  int? get userSchoolRank => _xpSummary?.schoolRank?.rank;
  int? get userGradeRank => _xpSummary?.gradeRank?.rank;
  
  /// Toplam XP
  int get totalXp {
    if (_userLeague != null && _userLeague!.totalXp > 0) {
      return _userLeague!.totalXp;
    }
    if (_xpSummary != null && _xpSummary!.totalXp > 0) {
      return _xpSummary!.totalXp;
    }
    return 0;
  }

  int get todayXp => _xpSummary?.todayXp ?? 0;
  int get weekXp => _xpSummary?.weekXp ?? 0;
  int get currentStreak => _xpSummary?.currentStreak ?? 0;

  // ==================== YENİ LİG SİSTEMİ ====================

  /// Tüm ligleri getir (Bronz, Gümüş, Altın, Platin, Elmas)
  Future<void> loadLeagues() async {
    try {
      final response = await _apiService.get('/api/League');
      
      if (_apiService.isSuccess(response)) {
        final dynamic data = jsonDecode(response.body);
        if (data is List) {
          _leagues = data.map((l) => LeagueDto.fromJson(l)).toList();
          _leagues.sort((a, b) => a.rankOrder.compareTo(b.rankOrder));
          notifyListeners();
        }
      }
    } catch (e) {
      print('Ligler yüklenemedi: $e');
    }
  }

  /// Kullanıcının lig durumunu getir
  Future<void> loadUserLeague() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    
    try {
      final response = await _apiService.get('/api/League/my-league');
      
      if (_apiService.isSuccess(response)) {
        final dynamic data = jsonDecode(response.body);
        if (data is Map<String, dynamic>) {
          _userLeague = UserLeagueDto.fromJson(data);
        }
      } else {
        try {
          final errorData = jsonDecode(response.body);
          _error = errorData['message'] ?? 'Lig bilgisi yüklenemedi';
        } catch (_) {
          _error = 'Lig bilgisi yüklenemedi';
        }
      }
    } catch (e) {
      _error = 'Bağlantı hatası: ${e.toString()}';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Tüm liglerin genel görünümünü getir
  Future<void> loadLeaguesOverview() async {
    try {
      final response = await _apiService.get('/api/League/overview');
      
      if (_apiService.isSuccess(response)) {
        final dynamic data = jsonDecode(response.body);
        if (data is Map<String, dynamic>) {
          _leaguesOverview = AllLeaguesOverviewDto.fromJson(data);
          notifyListeners();
        }
      }
    } catch (e) {
      print('Lig genel görünümü yüklenemedi: $e');
    }
  }

  /// Kullanıcının lig geçmişini getir
  Future<void> loadUserLeagueHistory() async {
    try {
      final response = await _apiService.get('/api/League/my-history');
      
      if (_apiService.isSuccess(response)) {
        final dynamic data = jsonDecode(response.body);
        if (data is List) {
          _leagueHistory = data.map((h) => UserLeagueHistoryDto.fromJson(h)).toList();
          notifyListeners();
        }
      }
    } catch (e) {
      print('Lig geçmişi yüklenemedi: $e');
    }
  }

  /// Belirli bir ligin sıralamasını getir
  Future<void> loadLeagueLeaderboard(int leagueId, {int limit = 100}) async {
    _isLoading = true;
    _selectedLeagueId = leagueId;
    _error = null;
    notifyListeners();
    
    try {
      final response = await _apiService.get(
        '/api/League/$leagueId/leaderboard',
        queryParams: {'limit': limit.toString()},
      );
      
      if (_apiService.isSuccess(response)) {
        final dynamic data = jsonDecode(response.body);
        if (data is Map<String, dynamic>) {
          _leagueLeaderboard = LeagueLeaderboardDto.fromJson(data);
        }
      } else {
        try {
          final errorData = jsonDecode(response.body);
          _error = errorData['message'] ?? 'Lig sıralaması yüklenemedi';
        } catch (_) {
          _error = 'Lig sıralaması yüklenemedi';
        }
      }
    } catch (e) {
      _error = 'Bağlantı hatası: ${e.toString()}';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Kullanıcının kendi liginin sıralamasını getir
  Future<void> loadMyLeagueLeaderboard({int limit = 100}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    
    try {
      final response = await _apiService.get(
        '/api/League/my-league/leaderboard',
        queryParams: {'limit': limit.toString()},
      );
      
      if (_apiService.isSuccess(response)) {
        final dynamic data = jsonDecode(response.body);
        if (data is Map<String, dynamic>) {
          _leagueLeaderboard = LeagueLeaderboardDto.fromJson(data);
          _selectedLeagueId = _leagueLeaderboard?.league.id;
        }
      } else {
        try {
          final errorData = jsonDecode(response.body);
          _error = errorData['message'] ?? 'Lig sıralaması yüklenemedi';
        } catch (_) {
          _error = 'Lig sıralaması yüklenemedi';
        }
      }
    } catch (e) {
      _error = 'Bağlantı hatası: ${e.toString()}';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Lig güncelleme kontrolü
  Future<LeagueChangeDto?> checkAndUpdateLeague() async {
    try {
      final response = await _apiService.post('/api/League/check-update', {});
      
      if (_apiService.isSuccess(response)) {
        final dynamic data = jsonDecode(response.body);
        if (data is Map<String, dynamic>) {
          final result = LeagueChangeDto.fromJson(data);
          
          if (result.hasChanged) {
            await loadUserLeague();
          }
          
          return result;
        }
      }
    } catch (e) {
      print('Lig güncelleme kontrolü başarısız: $e');
    }
    return null;
  }

  /// Yeni lig sistemi için tüm verileri yükle
  Future<void> loadLeagueData() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    
    try {
      await Future.wait([
        _apiService.get('/api/League').then((response) {
          if (_apiService.isSuccess(response)) {
            final dynamic data = jsonDecode(response.body);
            if (data is List) {
              _leagues = data.map((l) => LeagueDto.fromJson(l)).toList();
              _leagues.sort((a, b) => a.rankOrder.compareTo(b.rankOrder));
            }
          }
        }).catchError((e) {
          print('League API error: $e');
        }),
        _apiService.get('/api/League/my-league').then((response) {
          if (_apiService.isSuccess(response)) {
            final dynamic data = jsonDecode(response.body);
            if (data is Map<String, dynamic>) {
              _userLeague = UserLeagueDto.fromJson(data);
            }
          }
        }).catchError((e) {
          print('My-League API error: $e');
        }),
        _apiService.get('/api/League/overview').then((response) {
          if (_apiService.isSuccess(response)) {
            final dynamic data = jsonDecode(response.body);
            if (data is Map<String, dynamic>) {
              _leaguesOverview = AllLeaguesOverviewDto.fromJson(data);
            }
          }
        }).catchError((e) {
          print('Overview API error: $e');
        }),
        _apiService.get('/api/Leaderboard/xp/summary').then((response) {
          if (_apiService.isSuccess(response)) {
            final dynamic data = jsonDecode(response.body);
            if (data is Map<String, dynamic>) {
              _xpSummary = UserXpSummaryDto.fromJson(data);
            }
          }
        }).catchError((e) {
          print('XP Summary API error: $e');
        }),
      ]);
      
      if (_userLeague != null && _userLeague!.currentLeague.id > 0) {
        final response = await _apiService.get(
          '/api/League/${_userLeague!.currentLeague.id}/leaderboard',
          queryParams: {'limit': '100'},
        );
        if (_apiService.isSuccess(response)) {
          final dynamic data = jsonDecode(response.body);
          if (data is Map<String, dynamic>) {
            _leagueLeaderboard = LeagueLeaderboardDto.fromJson(data);
            _selectedLeagueId = _leagueLeaderboard?.league.id;
          }
        }
      }
    } catch (e) {
      _error = 'Lig verileri yüklenemedi: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Seçili ligi değiştir
  void selectLeague(int leagueId) {
    _selectedLeagueId = leagueId;
    loadLeagueLeaderboard(leagueId);
  }

  /// Kullanıcının mevcut lig adı
  String get currentLeagueName => _userLeague?.currentLeague.name ?? 'Bronz';
  
  /// Kullanıcının mevcut lig rengi
  int get currentLeagueColor => _userLeague?.currentLeague.colorValue ?? 0xFFCD7F32;
  
  /// Bir sonraki lige ilerleme yüzdesi
  double get leagueProgress => _userLeague?.progressPercentage ?? 0;
  
  /// Bir sonraki lige kalan XP
  int get xpToNextLeague => _userLeague?.xpToNextLeague ?? 0;
  
  /// Lig içi sıralama
  int get rankInLeague => _userLeague?.rankInLeague ?? 0;
  
  /// Ligteki toplam kullanıcı sayısı
  int get totalUsersInLeague => _userLeague?.totalUsersInLeague ?? 0;

  void clearError() {
    _error = null;
    notifyListeners();
  }
}

