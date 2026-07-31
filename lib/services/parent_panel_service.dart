import 'dart:convert';
import '../models/parent_panel_models.dart';
import '../models/sis_models.dart';
import '../models/accounting_models.dart';
import 'api_service.dart';

class ParentPanelService {
  final ApiService _apiService = ApiService();

  Future<ParentDashboard> getDashboard() async {
    try {
      final response = await _apiService.get('/api/ParentPanel/dashboard');
      if (_apiService.isSuccess(response)) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        return ParentDashboard.fromJson(data);
      } else {
        throw Exception('Failed to load dashboard: ${response.statusCode}');
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<List<TrialExamProgress>> getTrialExams({String? examType}) async {
    try {
      final response = await _apiService.get(
        '/api/ParentPanel/trial-exams',
        queryParams: examType == null ? null : {'examType': examType},
      );
      if (_apiService.isSuccess(response)) {
        final data = jsonDecode(response.body) as List<dynamic>;
        return data
            .map((e) => TrialExamProgress.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList();
      } else {
        throw Exception('Failed to load trial exams: ${response.statusCode}');
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<Appointment> requestAppointment({
    required bool forParent,
    required int teacherId,
    String? notes,
  }) async {
    try {
      if (forParent) {
        try {
          final response = await _apiService.post(
            '/api/ParentPanel/appointments/request',
            {
              'teacherId': teacherId,
              if (notes != null && notes.trim().isNotEmpty) 'notes': notes.trim(),
            },
          );
          if (_apiService.isSuccess(response)) {
            final data = jsonDecode(response.body) as Map<String, dynamic>;
            return Appointment.fromJson(data);
          }
        } catch (e) {
          // Fallback on error or failure status
        }
      }

      final response = await _apiService.post(
        '/api/StudentPanel/appointments/request',
        {
          'teacherId': teacherId,
          if (notes != null && notes.trim().isNotEmpty) 'notes': notes.trim(),
        },
      );
      if (_apiService.isSuccess(response)) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        return Appointment.fromJson(data);
      } else {
        throw Exception('Failed to request appointment: ${response.statusCode}');
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<List<Appointment>> getAppointments({required bool forParent}) async {
    try {
      final endpoint = forParent
          ? '/api/ParentPanel/appointments'
          : '/api/StudentPanel/appointments';
      final response = await _apiService.get(endpoint);
      if (_apiService.isSuccess(response)) {
        final data = jsonDecode(response.body) as List<dynamic>;
        return data
            .map((e) => Appointment.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList();
      } else {
        throw Exception('Failed to load appointments: ${response.statusCode}');
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<List<TeacherInfo>> getTeachers({required bool forParent}) async {
    try {
      if (forParent) {
        try {
          final response = await _apiService.get('/api/ParentPanel/teachers');
          if (_apiService.isSuccess(response)) {
            final data = jsonDecode(response.body) as List<dynamic>;
            final list = data
                .map((e) => TeacherInfo.fromJson(Map<String, dynamic>.from(e as Map)))
                .toList();
            if (list.isNotEmpty) {
              return list;
            }
          }
        } catch (e) {
          // Fallback to student endpoint on error
        }
      }

      final response = await _apiService.get('/api/StudentPanel/appointments/teachers');
      if (_apiService.isSuccess(response)) {
        final data = jsonDecode(response.body) as List<dynamic>;
        return data
            .map((e) => TeacherInfo.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList();
      } else {
        throw Exception('Failed to load teachers: ${response.statusCode}');
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<List<Homework>> getStudentHomeworks() async {
    try {
      final response = await _apiService.get('/api/ParentPanel/student-homeworks');
      if (_apiService.isSuccess(response)) {
        final data = jsonDecode(response.body) as List<dynamic>;
        return data
            .map((e) => Homework.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList();
      } else {
        throw Exception('Failed to load homeworks: ${response.statusCode}');
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<StudyStats> getStudentStudyStats() async {
    try {
      final response = await _apiService.get('/api/ParentPanel/student-study-stats');
      if (_apiService.isSuccess(response)) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        return StudyStats.fromJson(data);
      } else {
        throw Exception('Failed to load study stats: ${response.statusCode}');
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<List<ParentMessage>> getMessages() async {
    try {
      final response = await _apiService.get('/api/ParentPanel/messages');
      if (_apiService.isSuccess(response)) {
        final data = jsonDecode(response.body) as List<dynamic>;
        return data
            .map((e) => ParentMessage.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList();
      } else {
        throw Exception('Failed to load messages: ${response.statusCode}');
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<List<DailySchedule>> getStudentSchedule() async {
    try {
      final response = await _apiService.get('/api/ParentPanel/student-schedule');
      if (_apiService.isSuccess(response)) {
        final List<dynamic> data = jsonDecode(response.body) as List<dynamic>;
        
        final Map<int, List<DailyScheduleItem>> grouped = {};
        for (var item in data) {
          final scheduleItem = DailyScheduleItem.fromJson(Map<String, dynamic>.from(item as Map));
          grouped.putIfAbsent(scheduleItem.dayOfWeek, () => []).add(scheduleItem);
        }

        final List<String> dayNames = ['Pazar', 'Pazartesi', 'Salı', 'Çarşamba', 'Perşembe', 'Cuma', 'Cumartesi'];
        return List.generate(7, (dayIdx) {
          final items = grouped[dayIdx] ?? [];
          return DailySchedule(
            dayOfWeek: dayIdx,
            dayName: dayNames[dayIdx],
            schedules: items,
            totalMinutes: items.fold(0, (sum, item) => sum + item.durationMinutes),
          );
        });
      } else {
        throw Exception('Failed to load student schedule: ${response.statusCode}');
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<TrialExamProgress?> getTrialExamDetail(int id) async {
    try {
      final response = await _apiService.get('/api/ParentPanel/trial-exams/$id');
      if (_apiService.isSuccess(response)) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        return TrialExamProgress.fromJson(data);
      } else {
        throw Exception('Failed to load trial exam detail: ${response.statusCode}');
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<StudentGradebookSummaryDto> getStudentGradebookSummary(int studentId, {String? semester}) async {
    try {
      final response = await _apiService.get(
        '/api/Gradebook/student/$studentId/summary',
        queryParams: semester == null ? null : {'semester': semester},
      );
      if (_apiService.isSuccess(response)) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        return StudentGradebookSummaryDto.fromJson(data);
      } else {
        throw Exception('Öğrenci sınav notları yüklenemedi: ${response.statusCode}');
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<List<PaymentPlan>> getMyInstallments() async {
    try {
      final response = await _apiService.get('/api/Accounting/my-installments');
      if (_apiService.isSuccess(response)) {
        final List<dynamic> data = jsonDecode(response.body) as List<dynamic>;
        return data
            .map((e) => PaymentPlan.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList();
      } else {
        throw Exception('Taksit bilgileri yüklenemedi: ${response.statusCode}');
      }
    } catch (e) {
      rethrow;
    }
  }
}
