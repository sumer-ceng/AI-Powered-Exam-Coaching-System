import 'dart:convert';
import '../models/study_schedule_model.dart';
import 'api_service.dart';

class StudyProgramService {
  final ApiService _api = ApiService();

  Future<List<StudySchedule>> generateSchedule(GenerateScheduleRequest request) async {
    try {
      final response = await _api.post(
        '/api/StudySchedule/generate',
        request.toJson(),
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((json) => StudySchedule.fromJson(json)).toList();
      } else {
        // Try to decode backend error message
        String errorMessage = 'Sunucu Hatası (${response.statusCode})';
        try {
          // If backend returns a raw text error
          if (response.body.isNotEmpty) {
            errorMessage = response.body; 
          }
        } catch (_) {}
        
        throw Exception(errorMessage);
      }
    } catch (e) {
      throw Exception('Program oluşturulamadı: $e');
    }
  }

  Future<List<StudySchedule>> getActiveSchedule() async {
    try {
      final response = await _api.get('/api/StudySchedule');
      
      if (response.statusCode == 200) {
        final decoded = json.decode(response.body);
        final List<StudySchedule> schedules = [];
        if (decoded is List) {
          for (final day in decoded) {
            final List<dynamic> daySchedules = day['schedules'] as List<dynamic>? ?? [];
            for (final item in daySchedules) {
              schedules.add(StudySchedule.fromJson(item as Map<String, dynamic>));
            }
          }
        } else if (decoded is Map && decoded.containsKey('schedules')) {
          final List<dynamic> daySchedules = decoded['schedules'] as List<dynamic>? ?? [];
          for (final item in daySchedules) {
            schedules.add(StudySchedule.fromJson(item as Map<String, dynamic>));
          }
        }
        return schedules;
      } else if (response.statusCode == 404) {
        // Some environments expose schedules under Pomodoro endpoints.
        final fallbackResponse = await _api.get('/api/Pomodoro/schedule/weekly');
        if (fallbackResponse.statusCode == 200) {
          final List<dynamic> weeklyData = json.decode(fallbackResponse.body);
          final List<StudySchedule> schedules = [];

          for (final day in weeklyData) {
            final List<dynamic> daySchedules = day['schedules'] as List<dynamic>? ?? [];
            for (final item in daySchedules) {
              schedules.add(StudySchedule.fromJson(item as Map<String, dynamic>));
            }
          }

          return schedules;
        }
        throw Exception('Program getirilemedi: ${fallbackResponse.statusCode}');
      } else {
        throw Exception('Program getirilemedi: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Program getirilirken hata oluştu: $e');
    }
  }
}
