import 'dart:async';
import 'dart:convert';
import 'dart:io';
import '../models/auth_models.dart';
import 'api_service.dart';

/// Authentication Service - Login ve Register işlemleri
class AuthService {
  final ApiService _apiService;

  AuthService({ApiService? apiService}) 
      : _apiService = apiService ?? ApiService();

  /// Token'ı ayarla (stored token için - app restart)
  void setAuthToken(String? token) {
    _apiService.setAuthToken(token);
  }

  /// Kullanıcı girişi
  Future<AuthResponse> login({
    required String email,
    required String password,
  }) async {
    try {
      final request = LoginRequest(email: email, password: password);
      final response = await _apiService.post(
        '/api/Auth/login',
        request.toJson(),
      );

      // Response status code'u kontrol et - 401, 400 gibi hataları direkt yakala
      if (response.statusCode == 401 || response.statusCode == 400 || response.statusCode == 403) {
        try {
          final errorData = jsonDecode(response.body) as Map<String, dynamic>;
          final errorMessage = errorData['message'] ?? errorData['Message'] ?? 'E-posta veya şifre hatalı';
          print('AuthService: Login failed - ${response.statusCode}: $errorMessage');
          throw Exception(errorMessage);
        } catch (e) {
          if (e is Exception) rethrow;
          throw Exception('E-posta veya şifre hatalı');
        }
      }

      // Başarılı response'u parse et
      final authResponse = _apiService.handleResponse<AuthResponse>(
        response,
        (data) => AuthResponse.fromJson(data),
      );

      // Token kontrolü - eğer token yoksa hata fırlat
      if (authResponse.token.isEmpty) {
        throw Exception('Token alınamadı');
      }

      // Token'ı API service'e kaydet
      _apiService.setAuthToken(authResponse.token);

      return authResponse;
    } on ApiError catch (e) {
      print('AuthService: API Error - ${e.statusCode}: ${e.message}');
      throw Exception(e.message);
    } on SocketException catch (e) {
      throw Exception('Bağlantı hatası: API\'ye ulaşılamıyor.\nHata: ${e.message}\n\nLütfen:\n1. Backend\'in çalıştığından emin olun\n2. IP adresi ve port\'un doğru olduğundan emin olun\n3. Aynı ağda olduğunuzdan emin olun');
    } on TimeoutException catch (e) {
      throw Exception('Zaman aşımı: API yanıt vermedi.\nLütfen:\n1. Backend\'in çalıştığından emin olun\n2. Doğru IP adresi ve port kullandığınızdan emin olun\n3. Firewall ayarlarını kontrol edin');
    } catch (e) {
      throw Exception('Giriş hatası: ${e.toString()}');
    }
  }

  /// Kullanıcı kaydı
  Future<AuthResponse> register({
    required String name,
    required String email,
    required String password,
    String? surname,
  }) async {
    try {
      final request = RegisterRequest(
        email: email,
        password: password,
        name: name,
        surname: surname,
      );

      final response = await _apiService.post(
        '/api/Auth/register',
        request.toJson(),
      );

      // Response status code'u kontrol et - 400, 409 gibi hataları direkt yakala
      if (response.statusCode == 400 || response.statusCode == 409 || response.statusCode == 401 || response.statusCode == 403) {
        try {
          final errorData = jsonDecode(response.body) as Map<String, dynamic>;
          final errorMessage = errorData['message'] ?? errorData['Message'] ?? 'Kayıt başarısız oldu';
          print('AuthService: Register failed - ${response.statusCode}: $errorMessage');
          throw Exception(errorMessage);
        } catch (e) {
          if (e is Exception) rethrow;
          throw Exception('Kayıt başarısız oldu');
        }
      }

      // Başarılı response'u parse et
      final authResponse = _apiService.handleResponse<AuthResponse>(
        response,
        (data) => AuthResponse.fromJson(data),
      );

      // Token kontrolü - eğer token yoksa hata fırlat
      if (authResponse.token.isEmpty) {
        throw Exception('Token alınamadı');
      }

      // Token'ı API service'e kaydet
      _apiService.setAuthToken(authResponse.token);

      return authResponse;
    } on ApiError catch (e) {
      print('AuthService: API Error - ${e.statusCode}: ${e.message}');
      throw Exception(e.message);
    } on SocketException catch (e) {
      throw Exception('Bağlantı hatası: API\'ye ulaşılamıyor.\nHata: ${e.message}\n\nLütfen:\n1. Backend\'in çalıştığından emin olun\n2. IP adresi ve port\'un doğru olduğundan emin olun\n3. Aynı ağda olduğunuzdan emin olun');
    } on TimeoutException catch (e) {
      throw Exception('Zaman aşımı: API yanıt vermedi.\nLütfen:\n1. Backend\'in çalıştığından emin olun\n2. Doğru IP adresi ve port kullandığınızdan emin olun\n3. Firewall ayarlarını kontrol edin');
    } catch (e) {
      throw Exception('Kayıt hatası: ${e.toString()}');
    }
  }

  Future<AuthResponse> parentLogin({
    required String email,
    required String password,
  }) async {
    try {
      final request = LoginRequest(email: email, password: password);
      final response = await _apiService.post(
        '/api/ParentAuth/login',
        request.toJson(),
      );

      if (response.statusCode == 401 || response.statusCode == 400 || response.statusCode == 403) {
        try {
          final errorData = jsonDecode(response.body) as Map<String, dynamic>;
          final errorMessage = errorData['message'] ?? errorData['Message'] ?? 'Veli girişi başarısız';
          throw Exception(errorMessage);
        } catch (e) {
          if (e is Exception) rethrow;
          throw Exception('Veli girişi başarısız');
        }
      }

      final authResponse = _apiService.handleResponse<AuthResponse>(
        response,
        (data) => AuthResponse.fromJson(data),
      );

      if (authResponse.token.isEmpty) {
        throw Exception('Token alınamadı');
      }

      _apiService.setAuthToken(authResponse.token);
      return authResponse;
    } catch (e) {
      throw Exception('Veli giriş hatası: ${e.toString()}');
    }
  }

  Future<AuthResponse> parentRegister({
    required String name,
    required String surname,
    required String email,
    required String password,
    required int studentId,
  }) async {
    try {
      final request = ParentRegisterRequest(
        email: email,
        password: password,
        name: name,
        surname: surname,
        studentId: studentId,
      );

      final response = await _apiService.post(
        '/api/ParentAuth/register',
        request.toJson(),
      );

      if (response.statusCode == 400 || response.statusCode == 409 || response.statusCode == 401 || response.statusCode == 403) {
        try {
          final errorData = jsonDecode(response.body) as Map<String, dynamic>;
          final errorMessage = errorData['message'] ?? errorData['Message'] ?? 'Veli kaydı başarısız';
          throw Exception(errorMessage);
        } catch (e) {
          if (e is Exception) rethrow;
          throw Exception('Veli kaydı başarısız');
        }
      }

      final authResponse = _apiService.handleResponse<AuthResponse>(
        response,
        (data) => AuthResponse.fromJson(data),
      );

      if (authResponse.token.isEmpty) {
        throw Exception('Token alınamadı');
      }

      _apiService.setAuthToken(authResponse.token);
      return authResponse;
    } catch (e) {
      throw Exception('Veli kayıt hatası: ${e.toString()}');
    }
  }

  Future<AuthResponse> teacherLogin({
    required String email,
    required String password,
  }) async {
    try {
      final request = LoginRequest(email: email, password: password);
      final response = await _apiService.post(
        '/api/StaffAuth/login',
        request.toJson(),
      );

      if (response.statusCode == 401 || response.statusCode == 400 || response.statusCode == 403) {
        try {
          final errorData = jsonDecode(response.body) as Map<String, dynamic>;
          final errorMessage = errorData['message'] ?? errorData['Message'] ?? 'Personel girişi başarısız';
          throw Exception(errorMessage);
        } catch (e) {
          if (e is Exception) rethrow;
          throw Exception('Personel girişi başarısız');
        }
      }

      final authResponse = _apiService.handleResponse<AuthResponse>(
        response,
        (data) => AuthResponse.fromJson(data),
      );

      if (authResponse.token.isEmpty) {
        throw Exception('Token alınamadı');
      }

      _apiService.setAuthToken(authResponse.token);
      return authResponse;
    } catch (e) {
      throw Exception('Personel giriş hatası: ${e.toString()}');
    }
  }

  Future<AuthResponse> teacherRegister({
    required String name,
    required String surname,
    required String email,
    required String password,
  }) async {
    throw Exception('Öğretmen kaydı sadece rehberlik panelinden yapılabilir.');
  }

  Future<AuthResponse> superAdminLogin({
    required String email,
    required String password,
  }) async {
    try {
      final request = LoginRequest(email: email, password: password);
      final response = await _apiService.post(
        '/api/SystemAdminAuth/login',
        request.toJson(),
      );

      if (response.statusCode == 401 || response.statusCode == 400 || response.statusCode == 403) {
        try {
          final errorData = jsonDecode(response.body) as Map<String, dynamic>;
          final errorMessage = errorData['message'] ?? errorData['Message'] ?? 'Sistem Admin girişi başarısız';
          throw Exception(errorMessage);
        } catch (e) {
          if (e is Exception) rethrow;
          throw Exception('Sistem Admin girişi başarısız');
        }
      }

      final authResponse = _apiService.handleResponse<AuthResponse>(
        response,
        (data) => AuthResponse.fromJson(data),
      );

      if (authResponse.token.isEmpty) {
        throw Exception('Token alınamadı');
      }

      _apiService.setAuthToken(authResponse.token);
      return authResponse;
    } catch (e) {
      throw Exception('Sistem Admin giriş hatası: ${e.toString()}');
    }
  }

  /// Logout - Token'ı temizle
  void logout() {
    _apiService.clearAuthToken();
  }

  /// Token yenileme (Refresh Token)
  /// POST /api/Auth/refresh-token
  Future<AuthResponse> refreshToken(String token) async {
    try {
      final body = {
        'token': token,
      };

      final response = await _apiService.post(
        '/api/Auth/refresh-token',
        body,
      );

      if (response.statusCode == 401 || response.statusCode == 400 || response.statusCode == 403) {
        try {
          final errorData = jsonDecode(response.body) as Map<String, dynamic>;
          final errorMessage = errorData['message'] ?? errorData['Message'] ?? 'Oturum yenilenemedi';
          throw Exception(errorMessage);
        } catch (e) {
          if (e is Exception) rethrow;
          throw Exception('Oturum yenilenemedi');
        }
      }

      final authResponse = _apiService.handleResponse<AuthResponse>(
        response,
        (data) => AuthResponse.fromJson(data),
      );

      // Yeni access token'ı API service'e kaydet
      _apiService.setAuthToken(authResponse.token);

      return authResponse;
    } catch (e) {
      throw Exception('Token yenileme hatası: ${e.toString()}');
    }
  }
}

