import 'dart:convert';
import 'api_service.dart';

class B2BService {
  final ApiService _apiService = ApiService();

  /// Rehber Öğretmen (Counselor) için Branş Öğretmeni (Teacher) Ekleme
  /// POST /api/counselor/create-teacher
  Future<Map<String, dynamic>> createTeacher({
    required String name,
    required String surname,
    required String email,
    required String password,
    required String branch,
  }) async {
    try {
      final body = {
        'name': name,
        'surname': surname,
        'email': email,
        'password': password,
        'branch': branch,
      };

      final response = await _apiService.post('/api/Counselor/create-teacher', body);
      final responseBody = jsonDecode(response.body);

      if (response.statusCode >= 200 && response.statusCode < 300) {
        return {
          'success': true,
          'message': responseBody['message'] ?? 'Öğretmen başarıyla eklendi.',
          'teacherId': responseBody['teacherId'],
        };
      } else {
        return {
          'success': false,
          'message': responseBody['message'] ?? 'Öğretmen eklenirken bir hata oluştu.',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Bağlantı hatası: ${e.toString()}',
      };
    }
  }

  /// Öğretmen / Rehber Öğretmen için Öğrenci (ve Veli) Ekleme
  /// POST /api/teacherpanel/create-student
  Future<Map<String, dynamic>> createStudent({
    required String name,
    required String surname,
    required String email,
    required String password,
    String? parentName,
    String? parentSurname,
    String? parentEmail,
    String? parentPassword,
  }) async {
    try {
      final body = {
        'name': name,
        'surname': surname,
        'email': email,
        'password': password,
        if (parentEmail != null && parentEmail.isNotEmpty) ...{
          'parentEmail': parentEmail,
          'parentName': parentName ?? 'Veli',
          'parentSurname': parentSurname ?? surname,
          'parentPassword': parentPassword ?? password,
        }
      };

      final response = await _apiService.post('/api/TeacherPanel/create-student', body);
      final responseBody = jsonDecode(response.body);

      if (response.statusCode >= 200 && response.statusCode < 300) {
        return {
          'success': true,
          'message': responseBody['message'] ?? 'Öğrenci başarıyla eklendi.',
          'studentId': responseBody['studentId'],
        };
      } else {
        return {
          'success': false,
          'message': responseBody['message'] ?? 'Öğrenci eklenirken bir hata oluştu.',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Bağlantı hatası: ${e.toString()}',
      };
    }
  }

  /// Toplu Öğretmen Ekleme (Bulk Create Teachers)
  /// POST /api/Counselor/bulk-create-teachers
  Future<Map<String, dynamic>> bulkCreateTeachers(List<Map<String, dynamic>> teachers) async {
    try {
      final body = {
        'teachers': teachers,
      };

      final response = await _apiService.post('/api/Counselor/bulk-create-teachers', body);
      final responseBody = jsonDecode(response.body);

      if (response.statusCode >= 200 && response.statusCode < 300) {
        return {
          'success': true,
          'message': responseBody['message'] ?? 'Toplu öğretmen ekleme başarılı.',
          'successCount': responseBody['successCount'],
          'errorCount': responseBody['errorCount'],
          'details': responseBody['details'],
        };
      } else {
        return {
          'success': false,
          'message': responseBody['message'] ?? 'Toplu öğretmen eklenirken hata oluştu.',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Bağlantı hatası: ${e.toString()}',
      };
    }
  }

  /// Toplu Öğrenci (ve Veli) Ekleme (Bulk Create Students)
  /// POST /api/Counselor/bulk-create-students
  Future<Map<String, dynamic>> bulkCreateStudents(List<Map<String, dynamic>> students) async {
    try {
      final body = {
        'students': students,
      };

      final response = await _apiService.post('/api/Counselor/bulk-create-students', body);
      final responseBody = jsonDecode(response.body);

      if (response.statusCode >= 200 && response.statusCode < 300) {
        return {
          'success': true,
          'message': responseBody['message'] ?? 'Toplu öğrenci ekleme başarılı.',
          'successCount': responseBody['successCount'],
          'errorCount': responseBody['errorCount'],
          'details': responseBody['details'],
        };
      } else {
        return {
          'success': false,
          'message': responseBody['message'] ?? 'Toplu öğrenci eklenirken hata oluştu.',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Bağlantı hatası: ${e.toString()}',
      };
    }
  }
}
