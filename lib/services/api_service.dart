import 'dart:convert';
import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';
import '../models/auth_models.dart';

/// Base API Service - Tüm API çağrıları için temel sınıf
class ApiService {
  static final String baseUrl = dotenv.env['BASE_API_URL'] ?? 'http://localhost:5107';
  
  final http.Client _client;
  String? _authToken;

  // Singleton pattern for shared token across app
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal() : _client = http.Client();

  // For testing
  ApiService.withClient(http.Client client) : _client = client;

  /// Auth token'ı ayarla (login sonrası)
  void setAuthToken(String? token) {
    _authToken = token;
  }

  /// Auth token'ı al
  String? get authToken => _authToken;

  /// Auth token'ı temizle (logout sonrası)
  void clearAuthToken() {
    _authToken = null;
  }

  /// Base headers - Tüm isteklerde kullanılır
  Map<String, String> get _headers => {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'ngrok-skip-browser-warning': 'true', // Ngrok browser warning'i atla
        if (_authToken != null) 'Authorization': 'Bearer $_authToken',
      };

  /// GET isteği gönder
  Future<http.Response> get(
    String endpoint, {
    Map<String, String>? queryParams,
    Duration timeout = const Duration(seconds: 60),
  }) async {
    var url = Uri.parse('$baseUrl$endpoint');
    if (queryParams != null && queryParams.isNotEmpty) {
      url = url.replace(queryParameters: queryParams);
    }
    
    _logRequest('GET', url.toString());

    try {
      final response = await _client
          .get(url, headers: _headers)
          .timeout(
            timeout,
            onTimeout: () {
              throw TimeoutException(
                'API yanıt vermedi. Bağlantı zaman aşımına uğradı.',
                timeout,
              );
            },
          );

      final decodedBody = utf8.decode(response.bodyBytes);
      final utf8Response = http.Response(
        decodedBody,
        response.statusCode,
        headers: response.headers,
        isRedirect: response.isRedirect,
        persistentConnection: response.persistentConnection,
        request: response.request,
      );

      _logResponse(utf8Response.statusCode, utf8Response.body);
      return utf8Response;
    } on SocketException catch (e) {
      _logError('API Socket Error: ${e.message}');
      rethrow;
    } on TimeoutException catch (e) {
      _logError('API Timeout Error: ${e.message}');
      rethrow;
    } catch (e) {
      _logError('API Error: $e');
      rethrow;
    }
  }

  /// POST isteği gönder
  Future<http.Response> post(
    String endpoint,
    dynamic body, {
    Duration timeout = const Duration(seconds: 60),
  }) async {
    final url = Uri.parse('$baseUrl$endpoint');
    
    _logRequest('POST', url.toString(), body: body);

    try {
      final response = await _client
          .post(
            url,
            headers: _headers,
            body: jsonEncode(body),
          )
          .timeout(
            timeout,
            onTimeout: () {
              throw TimeoutException(
                'API yanıt vermedi. Bağlantı zaman aşımına uğradı.',
                timeout,
              );
            },
          );

      final decodedBody = utf8.decode(response.bodyBytes);
      final utf8Response = http.Response(
        decodedBody,
        response.statusCode,
        headers: response.headers,
        isRedirect: response.isRedirect,
        persistentConnection: response.persistentConnection,
        request: response.request,
      );

      _logResponse(utf8Response.statusCode, utf8Response.body);
      return utf8Response;
    } on SocketException catch (e) {
      _logError('API Socket Error: ${e.message}');
      rethrow;
    } on TimeoutException catch (e) {
      _logError('API Timeout Error: ${e.message}');
      rethrow;
    } catch (e) {
      _logError('API Error: $e');
      rethrow;
    }
  }

  /// PUT isteği gönder
  Future<http.Response> put(
    String endpoint,
    dynamic body, {
    Duration timeout = const Duration(seconds: 60),
  }) async {
    final url = Uri.parse('$baseUrl$endpoint');
    
    _logRequest('PUT', url.toString(), body: body);

    try {
      final response = await _client
          .put(
            url,
            headers: _headers,
            body: jsonEncode(body),
          )
          .timeout(
            timeout,
            onTimeout: () {
              throw TimeoutException(
                'API yanıt vermedi. Bağlantı zaman aşımına uğradı.',
                timeout,
              );
            },
          );

      final decodedBody = utf8.decode(response.bodyBytes);
      final utf8Response = http.Response(
        decodedBody,
        response.statusCode,
        headers: response.headers,
        isRedirect: response.isRedirect,
        persistentConnection: response.persistentConnection,
        request: response.request,
      );

      _logResponse(utf8Response.statusCode, utf8Response.body);
      return utf8Response;
    } on SocketException catch (e) {
      _logError('API Socket Error: ${e.message}');
      rethrow;
    } on TimeoutException catch (e) {
      _logError('API Timeout Error: ${e.message}');
      rethrow;
    } catch (e) {
      _logError('API Error: $e');
      rethrow;
    }
  }

  /// DELETE isteği gönder
  Future<http.Response> delete(
    String endpoint, {
    Duration timeout = const Duration(seconds: 60),
  }) async {
    final url = Uri.parse('$baseUrl$endpoint');
    
    _logRequest('DELETE', url.toString());

    try {
      final response = await _client
          .delete(url, headers: _headers)
          .timeout(
            timeout,
            onTimeout: () {
              throw TimeoutException(
                'API yanıt vermedi. Bağlantı zaman aşımına uğradı.',
                timeout,
              );
            },
          );

      final decodedBody = utf8.decode(response.bodyBytes);
      final utf8Response = http.Response(
        decodedBody,
        response.statusCode,
        headers: response.headers,
        isRedirect: response.isRedirect,
        persistentConnection: response.persistentConnection,
        request: response.request,
      );

      _logResponse(utf8Response.statusCode, utf8Response.body);
      return utf8Response;
    } on SocketException catch (e) {
      _logError('API Socket Error: ${e.message}');
      rethrow;
    } on TimeoutException catch (e) {
      _logError('API Timeout Error: ${e.message}');
      rethrow;
    } catch (e) {
      _logError('API Error: $e');
      rethrow;
    }
  }

  /// Response'u parse et ve hata kontrolü yap
  T handleResponse<T>(
    http.Response response,
    T Function(Map<String, dynamic>) parser,
  ) {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      try {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        return parser(data);
      } catch (e) {
        throw ApiError.fromString(
          'Yanıt parse edilemedi: ${e.toString()}',
          response.statusCode,
        );
      }
    } else {
      try {
        final errorData = jsonDecode(response.body) as Map<String, dynamic>;
        throw ApiError.fromJson(errorData, response.statusCode);
      } catch (e) {
        if (e is ApiError) rethrow;
        throw ApiError.fromString(
          'İstek başarısız: ${response.statusCode}',
          response.statusCode,
        );
      }
    }
  }

  /// Response'u liste olarak parse et
  List<T> handleListResponse<T>(
    http.Response response,
    T Function(Map<String, dynamic>) parser,
  ) {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      try {
        final data = jsonDecode(response.body) as List;
        return data.map((item) => parser(item as Map<String, dynamic>)).toList();
      } catch (e) {
        throw ApiError.fromString(
          'Yanıt parse edilemedi: ${e.toString()}',
          response.statusCode,
        );
      }
    } else {
      try {
        final errorData = jsonDecode(response.body) as Map<String, dynamic>;
        throw ApiError.fromJson(errorData, response.statusCode);
      } catch (e) {
        if (e is ApiError) rethrow;
        throw ApiError.fromString(
          'İstek başarısız: ${response.statusCode}',
          response.statusCode,
        );
      }
    }
  }

  /// Basit success response kontrolü
  bool isSuccess(http.Response response) {
    return response.statusCode >= 200 && response.statusCode < 300;
  }

  // Safe logging helpers for debug mode & sensitive data masking
  void _logRequest(String method, String url, {dynamic body}) {
    if (kDebugMode) {
      print('API Request: $method $url');
      if (body != null) {
        final maskedBody = _maskSensitiveData(body);
        print('API Body: $maskedBody');
      }
    }
  }

  void _logResponse(int statusCode, String body) {
    if (kDebugMode) {
      final maskedBody = _maskSensitiveResponse(body);
      print('API Response: $statusCode - $maskedBody');
    }
  }

  void _logError(String message) {
    if (kDebugMode) {
      print(message);
    }
  }

  dynamic _maskSensitiveData(dynamic data) {
    if (data is Map) {
      final Map<String, dynamic> masked = Map.from(data);
      final sensitiveKeys = ['password', 'token', 'accessToken', 'refreshToken', 'email'];
      for (final key in sensitiveKeys) {
        if (masked.containsKey(key)) {
          masked[key] = '********';
        }
      }
      return jsonEncode(masked);
    }
    return data.toString();
  }

  String _maskSensitiveResponse(String body) {
    try {
      final parsed = jsonDecode(body);
      if (parsed is Map<String, dynamic>) {
        final Map<String, dynamic> masked = Map.from(parsed);
        final sensitiveKeys = ['token', 'refreshToken', 'password', 'accessToken'];
        for (final key in sensitiveKeys) {
          if (masked.containsKey(key)) {
            masked[key] = '********';
          }
        }
        if (masked.containsKey('user') && masked['user'] is Map) {
          final Map<String, dynamic> userMap = Map.from(masked['user']);
          final userSensitiveKeys = ['email', 'password'];
          for (final key in userSensitiveKeys) {
            if (userMap.containsKey(key)) {
              userMap[key] = '********';
            }
          }
          masked['user'] = userMap;
        }
        return jsonEncode(masked);
      }
      return body;
    } catch (_) {
      return body;
    }
  }
}

