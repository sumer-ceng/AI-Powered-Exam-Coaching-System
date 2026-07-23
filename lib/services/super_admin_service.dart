import 'dart:convert';
import 'api_service.dart';

class SuperAdminService {
  final ApiService _apiService = ApiService();

  // Singleton pattern
  static final SuperAdminService _instance = SuperAdminService._internal();
  factory SuperAdminService() => _instance;
  SuperAdminService._internal();

  /// GET /api/SuperAdmin/dashboard
  Future<Map<String, dynamic>> getDashboard() async {
    final response = await _apiService.get('/api/SuperAdmin/dashboard');
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    }
    throw Exception('Dashboard istatistikleri yüklenemedi: ${response.statusCode}');
  }

  /// GET /api/SuperAdmin/schools
  Future<List<dynamic>> getSchools() async {
    final response = await _apiService.get('/api/SuperAdmin/schools');
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return jsonDecode(response.body) as List<dynamic>;
    }
    throw Exception('Okul listesi yüklenemedi: ${response.statusCode}');
  }

  /// PUT /api/SuperAdmin/schools/{id}/status
  Future<bool> updateSchoolStatus(int schoolId, bool isActive) async {
    final response = await _apiService.put(
      '/api/SuperAdmin/schools/$schoolId/status',
      {'isActive': isActive},
    );
    return response.statusCode >= 200 && response.statusCode < 300;
  }

  /// GET /api/SuperAdmin/users
  Future<List<dynamic>> getUsers() async {
    final response = await _apiService.get('/api/SuperAdmin/users');
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return jsonDecode(response.body) as List<dynamic>;
    }
    throw Exception('Kullanıcı listesi yüklenemedi: ${response.statusCode}');
  }

  /// GET /api/SuperAdmin/ai-logs
  Future<Map<String, dynamic>> getAiLogs() async {
    final response = await _apiService.get('/api/SuperAdmin/ai-logs');
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    }
    throw Exception('Yapay zeka logları yüklenemedi: ${response.statusCode}');
  }
}
