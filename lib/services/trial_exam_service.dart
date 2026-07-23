import '../models/trial_exam_models.dart';
import 'api_service.dart';

class TrialExamService {
  final ApiService _apiService;

  static final TrialExamService _instance = TrialExamService._internal();
  factory TrialExamService() => _instance;
  
  TrialExamService._internal() : _apiService = ApiService();

  // For testing
  TrialExamService.withApiService(ApiService apiService) : _apiService = apiService;

  /// Get all trial exams (List Response)
  Future<TrialExamListResponse> getTrialExams() async {
    try {
      final response = await _apiService.get('/api/TrialExam');
      return _apiService.handleResponse<TrialExamListResponse>(
        response,
        (data) => TrialExamListResponse.fromJson(data),
      );
    } catch (e) {
      print('TrialExamService Error (getTrialExams): $e');
      rethrow;
    }
  }

  /// Get specific trial exam by id
  Future<TrialExamDto> getTrialExam(int id) async {
    try {
      final response = await _apiService.get('/api/TrialExam/$id');
      return _apiService.handleResponse<TrialExamDto>(
        response,
        (data) => TrialExamDto.fromJson(data),
      );
    } catch (e) {
      print('TrialExamService Error (getTrialExam): $e');
      rethrow;
    }
  }

  /// Create a new trial exam
  Future<TrialExamDto> createTrialExam(CreateTrialExamRequest request) async {
    try {
      final response = await _apiService.post('/api/TrialExam', request.toJson());
      return _apiService.handleResponse<TrialExamDto>(
        response,
        (data) => TrialExamDto.fromJson(data),
      );
    } catch (e) {
      print('TrialExamService Error (createTrialExam): $e');
      rethrow;
    }
  }

  /// Update an existing trial exam
  Future<TrialExamDto> updateTrialExam(int id, UpdateTrialExamRequest request) async {
    try {
      final response = await _apiService.put('/api/TrialExam/$id', request.toJson());
      return _apiService.handleResponse<TrialExamDto>(
        response,
        (data) => TrialExamDto.fromJson(data),
      );
    } catch (e) {
      print('TrialExamService Error (updateTrialExam): $e');
      rethrow;
    }
  }

  /// Delete a trial exam
  Future<void> deleteTrialExam(int id) async {
    try {
      await _apiService.delete('/api/TrialExam/$id');
    } catch (e) {
      print('TrialExamService Error (deleteTrialExam): $e');
      rethrow;
    }
  }

  /// Get trial exam statistics
  Future<TrialExamStatsDto> getTrialExamStats() async {
    try {
      final response = await _apiService.get('/api/TrialExam/stats');
      return _apiService.handleResponse<TrialExamStatsDto>(
        response,
        (data) => TrialExamStatsDto.fromJson(data),
      );
    } catch (e) {
      print('TrialExamService Error (getTrialExamStats): $e');
      rethrow;
    }
  }
}
