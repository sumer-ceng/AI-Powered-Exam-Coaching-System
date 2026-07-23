import 'dart:convert';
import '../models/subject_model.dart';
import 'api_service.dart';

class SubjectService {
  final ApiService _api = ApiService();

  Future<List<Subject>> getSubjects() async {
    try {
      final response = await _api.get('/api/Subject');

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((json) => Subject.fromJson(json)).toList();
      } else {
        throw Exception('Dersler yüklenemedi: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Dersler yüklenemedi: $e');
    }
  }
}
