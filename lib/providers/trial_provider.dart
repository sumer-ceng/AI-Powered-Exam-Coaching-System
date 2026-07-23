import 'dart:convert';
import 'package:flutter/foundation.dart';
import '../services/api_service.dart';
import '../models/trial_exam_models.dart';

class TrialProvider extends ChangeNotifier {
  final ApiService _apiService = ApiService();
  
  List<TrialExamListItemDto> _trials = [];
  List<TrialExamDto> _detailedTrials = []; // Detaylı deneme verileri (ders skorları ile)
  TrialExamStatsDto? _stats;
  TrialExamDto? _selectedTrial;
  List<SubjectDto> _subjects = [];
  
  String? _selectedTrialType = 'TYT';
  bool _isLoading = false;
  String? _error;
  
  // Getters
  List<TrialExamListItemDto> get trials => _trials;
  List<TrialExamDto> get detailedTrials => _detailedTrials;
  TrialExamStatsDto? get stats => _stats;
  TrialExamDto? get selectedTrial => _selectedTrial;
  List<SubjectDto> get subjects => _subjects;
  String? get selectedTrialType => _selectedTrialType;
  bool get isLoading => _isLoading;
  String? get error => _error;
  
  List<TrialExamListItemDto> get filteredTrials {
    if (_selectedTrialType == null) return _trials;
    return _trials.where((trial) => trial.examType == _selectedTrialType).toList();
  }
  
  List<TrialExamListItemDto> get sortedTrials {
    final filtered = filteredTrials;
    filtered.sort((a, b) => b.examDate.compareTo(a.examDate));
    return filtered;
  }
  
  List<SubjectDto> get filteredSubjects {
    if (_selectedTrialType == null) return _subjects;
    return _subjects
        .where((s) => s.examType == _selectedTrialType || s.examType == 'BOTH')
        .toList();
  }
  
  void setSelectedTrialType(String? type) {
    _selectedTrialType = type;
    notifyListeners();
    // Reload data with new filter
    loadTrials(examType: type);
  }

  /// Denemeleri API'den yükle
  Future<void> loadTrials({String? examType}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    
    try {
      final queryParams = <String, String>{};
      if (examType != null) queryParams['examType'] = examType;
      
      final response = await _apiService.get(
        '/api/TrialExam',
        queryParams: queryParams.isNotEmpty ? queryParams : null,
      );
      
      if (_apiService.isSuccess(response)) {
        final data = jsonDecode(response.body);
        final listResponse = TrialExamListResponse.fromJson(data);
        _trials = listResponse.trials;
        _stats = listResponse.stats;
        _error = null;
      } else {
        _error = 'Denemeler yüklenemedi';
      }
    } catch (e) {
      _error = 'Bağlantı hatası: ${e.toString()}';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Tüm denemelerin detaylı bilgisini yükle (ders skorları ile, filtrelenmemiş)
  Future<void> loadDetailedTrials() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    
    try {
      // Önce tüm denemelerin listesini (filtresiz) çekiyoruz ki TYT ve AYT verileri eksik kalmasın
      final response = await _apiService.get('/api/TrialExam');
      if (_apiService.isSuccess(response)) {
        final data = jsonDecode(response.body);
        final listResponse = TrialExamListResponse.fromJson(data);
        final allTrialsList = listResponse.trials;
        
        _detailedTrials = [];
        
        // Tüm denemelerin detaylarını çek
        for (var trial in allTrialsList) {
          try {
            final detailResponse = await _apiService.get('/api/TrialExam/${trial.id}');
            if (_apiService.isSuccess(detailResponse)) {
              final detailData = jsonDecode(detailResponse.body);
              _detailedTrials.add(TrialExamDto.fromJson(detailData));
            }
          } catch (_) {
            // Hata durumunda diğer denemeleri çekmeye devam et
          }
        }
        
        // Tarihe göre sırala (grafikler için eskiden yeniye)
        _detailedTrials.sort((a, b) => a.examDate.compareTo(b.examDate));
        _error = null;
      } else {
        _error = 'Deneme detayları yüklenemedi';
      }
    } catch (e) {
      _error = 'Detaylar yüklenirken bağlantı hatası: ${e.toString()}';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Ders bazlı net gelişimini getir
  Map<String, List<MapEntry<DateTime, double>>> getSubjectNetProgress() {
    final Map<String, List<MapEntry<DateTime, double>>> result = {};
    
    for (var trial in _detailedTrials) {
      for (var score in trial.subjectScores) {
        if (!result.containsKey(score.subjectName)) {
          result[score.subjectName] = [];
        }
        result[score.subjectName]!.add(MapEntry(trial.examDate, score.netScore));
      }
    }
    
    return result;
  }

  /// Ders bazlı ortalama netler
  Map<String, double> getSubjectAverages() {
    final Map<String, List<double>> subjectNets = {};
    
    for (var trial in _detailedTrials) {
      for (var score in trial.subjectScores) {
        if (!subjectNets.containsKey(score.subjectName)) {
          subjectNets[score.subjectName] = [];
        }
        subjectNets[score.subjectName]!.add(score.netScore);
      }
    }
    
    final Map<String, double> averages = {};
    subjectNets.forEach((subject, nets) {
      if (nets.isNotEmpty) {
        averages[subject] = nets.reduce((a, b) => a + b) / nets.length;
      }
    });
    
    return averages;
  }
  
  /// Deneme detayını getir
  Future<TrialExamDto?> getTrialById(int id) async {
    _isLoading = true;
    notifyListeners();
    
    try {
      final response = await _apiService.get('/api/TrialExam/$id');
      
      if (_apiService.isSuccess(response)) {
        final data = jsonDecode(response.body);
        _selectedTrial = TrialExamDto.fromJson(data);
        return _selectedTrial;
      }
    } catch (e) {
      _error = 'Deneme detayı alınamadı: ${e.toString()}';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
    return null;
  }

  /// Yeni deneme oluştur
  Future<TrialExamDto?> createTrial(CreateTrialExamRequest request) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    
    try {
      final response = await _apiService.post(
        '/api/TrialExam',
        request.toJson(),
      );
      
      if (_apiService.isSuccess(response)) {
        final data = jsonDecode(response.body);
        final newTrial = TrialExamDto.fromJson(data);
        
        // Reload the list to get updated stats
        await loadTrials(examType: _selectedTrialType);
        await loadDetailedTrials();
        
        return newTrial;
      } else {
        final errorData = jsonDecode(response.body);
        _error = errorData['message'] ?? 'Deneme oluşturulamadı';
      }
    } catch (e) {
      _error = 'Bağlantı hatası: ${e.toString()}';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
    return null;
  }

  /// Deneme güncelle
  Future<TrialExamDto?> updateTrial(int id, UpdateTrialExamRequest request) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    
    try {
      final response = await _apiService.put(
        '/api/TrialExam/$id',
        request.toJson(),
      );
      
      if (_apiService.isSuccess(response)) {
        final data = jsonDecode(response.body);
        final updatedTrial = TrialExamDto.fromJson(data);
        
        // Reload the list
        await loadTrials(examType: _selectedTrialType);
        await loadDetailedTrials();
        
        return updatedTrial;
      } else {
        final errorData = jsonDecode(response.body);
        _error = errorData['message'] ?? 'Deneme güncellenemedi';
      }
    } catch (e) {
      _error = 'Bağlantı hatası: ${e.toString()}';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
    return null;
  }

  /// Deneme sil
  Future<bool> deleteTrial(int id) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    
    try {
      final response = await _apiService.delete('/api/TrialExam/$id');
      
      if (_apiService.isSuccess(response)) {
        // Reload the list
        await loadTrials(examType: _selectedTrialType);
        await loadDetailedTrials();
        return true;
      } else {
        final errorData = jsonDecode(response.body);
        _error = errorData['message'] ?? 'Deneme silinemedi';
      }
    } catch (e) {
      _error = 'Bağlantı hatası: ${e.toString()}';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
    return false;
  }

  /// Deneme istatistiklerini getir
  Future<TrialExamStatsDto?> getStats({String? examType}) async {
    try {
      final queryParams = <String, String>{};
      if (examType != null) queryParams['examType'] = examType;
      
      final response = await _apiService.get(
        '/api/TrialExam/stats',
        queryParams: queryParams.isNotEmpty ? queryParams : null,
      );
      
      if (_apiService.isSuccess(response)) {
        final data = jsonDecode(response.body);
        _stats = TrialExamStatsDto.fromJson(data);
        notifyListeners();
        return _stats;
      }
    } catch (e) {
      _error = 'İstatistikler alınamadı: ${e.toString()}';
    }
    return null;
  }

  /// Dersleri API'den yükle
  Future<void> loadSubjects({String? examType}) async {
    try {
      final queryParams = <String, String>{};
      if (examType != null) queryParams['examType'] = examType;
      
      final response = await _apiService.get(
        '/api/Subject',
        queryParams: queryParams.isNotEmpty ? queryParams : null,
      );
      
      if (_apiService.isSuccess(response)) {
        final data = jsonDecode(response.body) as List;
        _subjects = data.map((s) => SubjectDto.fromJson(s)).toList();
        notifyListeners();
      }
    } catch (e) {
      print('Dersler yüklenemedi: $e');
    }
  }

  /// Varsayılan dersleri oluştur (seed)
  Future<bool> seedSubjects() async {
    try {
      final response = await _apiService.post('/api/Subject/seed', {});
      
      if (_apiService.isSuccess(response)) {
        await loadSubjects();
        return true;
      }
    } catch (e) {
      _error = 'Dersler oluşturulamadı: ${e.toString()}';
    }
    return false;
  }

  // Helper methods for chart data
  List<MapEntry<DateTime, double>> getTotalNetProgress() {
    return _trials
        .map((trial) => MapEntry(trial.examDate, trial.totalNet))
        .toList()
      ..sort((a, b) => a.key.compareTo(b.key));
  }

  // Clear error
  void clearError() {
    _error = null;
    notifyListeners();
  }

  // ============================================
  // Backward compatibility methods for screens
  // ============================================

  /// For charts: Get total progress over time (int version)
  List<MapEntry<DateTime, int>> getTotalProgress() {
    return _trials
        .map((trial) => MapEntry(trial.examDate, trial.totalNet.round()))
        .toList()
      ..sort((a, b) => a.key.compareTo(b.key));
  }

  /// For charts: Get subject progress over time
  List<MapEntry<DateTime, int>> getSubjectProgress(String subject) {
    // Since we now store SubjectScores, we need to handle this differently
    // For now, return empty - would need full trial details
    return [];
  }

  /// For analysis: Get average scores by subject
  Map<String, double> getAverageScores() {
    // Would need to load detailed trial data with subject scores
    // For now, return a simple calculation based on total net
    if (_trials.isEmpty) return {};
    
    final avgNet = _trials.map((t) => t.totalNet).reduce((a, b) => a + b) / _trials.length;
    return {'Ortalama Net': avgNet};
  }
}
