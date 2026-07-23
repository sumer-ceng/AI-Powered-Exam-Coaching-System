import 'dart:convert';
import 'api_service.dart';
import '../models/announcement_model.dart';
import '../models/homework_model.dart';
import '../models/sis_models.dart';

class StudentPanelService {
  final ApiService _apiService = ApiService();

  Future<List<Announcement>> getMyAnnouncements() async {
    final response = await _apiService.get('/api/StudentPanel/announcements');
    // Backend non-2xx dönerse ApiService ApiError fırlatır.
    return _apiService.handleListResponse<Announcement>(
      response,
      (json) => Announcement.fromJson(json),
    );
  }

  Future<List<Homework>> getMyHomeworks() async {
    final response = await _apiService.get('/api/StudentPanel/homeworks');
    return _apiService.handleListResponse<Homework>(
      response,
      (json) => Homework.fromJson(json),
    );
  }

  Future<void> completeHomework(int homeworkId, {String? notes, String? fileName}) async {
    await _apiService.post('/api/StudentPanel/homeworks/$homeworkId/submit', {
      'submissionText': notes ?? '',
      'fileUrl': fileName ?? '',
    });
  }

  Future<Map<String, dynamic>> getDashboard() async {
    final response = await _apiService.get('/api/StudentPanel/dashboard');
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    }
    throw Exception('Öğrenci dashboard bilgileri yüklenemedi: ${response.statusCode}');
  }

  Future<StudentGradebookSummaryDto> getGradebookSummary(int studentId, {String? semester}) async {
    final response = await _apiService.get(
      '/api/Gradebook/student/$studentId/summary',
      queryParams: semester == null ? null : {'semester': semester},
    );
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return StudentGradebookSummaryDto.fromJson(jsonDecode(response.body));
    }
    throw Exception('Sınav notları yüklenemedi: ${response.statusCode}');
  }
}
