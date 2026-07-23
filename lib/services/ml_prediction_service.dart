import 'dart:convert';
import '../models/ml_prediction.dart';
import 'api_service.dart';

class MlPredictionService {
  final ApiService _apiService = ApiService();

  Future<TahminResponse?> getSayisalTahmin(SayisalTahminRequest request) async {
    try {
      final response = await _apiService.post(
        '/api/MlPrediction/sayisal-tahmin',
        request.toJson(),
      );

      if (_apiService.isSuccess(response)) {
        final decoded = jsonDecode(response.body);
        if (decoded['status'] == 'success' && decoded['data'] != null) {
          final tahminData = decoded['data']['ortalama_tahmin'];
          if (tahminData != null) {
            return TahminResponse.fromJson(tahminData);
          }
        }
        return null;
      }
      return null;
    } catch (e) {
      print('SayisalTahmin Error: $e');
      return null;
    }
  }

  Future<TahminResponse?> getTytTahmin(TytTahminRequest request) async {
    try {
      final response = await _apiService.post(
        '/api/MlPrediction/tyt-tahmin',
        request.toJson(),
      );

      if (_apiService.isSuccess(response)) {
        final decoded = jsonDecode(response.body);
        if (decoded['status'] == 'success' && decoded['data'] != null) {
          final tahminData = decoded['data']['ortalama_tahmin'];
          if (tahminData != null) {
            return TahminResponse.fromJson(tahminData);
          }
        }
        return null;
      }
      return null;
    } catch (e) {
      print('TytTahmin Error: $e');
      return null;
    }
  }
}
