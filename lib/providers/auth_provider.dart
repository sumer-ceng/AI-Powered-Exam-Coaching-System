import 'dart:convert';
import 'package:flutter/foundation.dart';
import '../models/auth_models.dart';
import '../services/auth_service.dart';
import '../services/secure_store.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _service;
  bool _loading = false;
  String? _error;
  bool _loggedIn = false;
  bool _initialized = false;
  User? _user;

  bool get loading => _loading;
  String? get error => _error;
  bool get loggedIn => _loggedIn;
  bool get initialized => _initialized;
  User? get user => _user;
  
  // Convenience getters
  String get userName => _user?.fullName ?? 'Kullanıcı';
  String get userEmail => _user?.email ?? '';

  AuthProvider(this._service);

  Future<void> initialize() async {
    try {
      final token = await SecureStore.getAccessToken();
      _loggedIn = token != null && token.isNotEmpty;
      
      // Token'ı ApiService'e de set et (tüm API çağrıları için)
      if (_loggedIn && token != null) {
        _service.setAuthToken(token);
        
        // Kayıtlı kullanıcı bilgilerini yükle
        await _loadStoredUserInfo();
      }
    } catch (_) {
      _loggedIn = false;
    } finally {
      _initialized = true;
      notifyListeners();
    }
  }

  Future<void> _loadStoredUserInfo() async {
    try {
      final userJson = await SecureStore.getUserInfo();
      if (userJson != null) {
        final userData = jsonDecode(userJson);
        _user = User.fromJson(userData);
      }
    } catch (e) {
      print('AuthProvider: Stored user info load error: $e');
    }
  }

  Future<void> _saveUserInfo(User user) async {
    try {
      final userJson = jsonEncode({
        'id': user.id,
        'name': user.name,
        'surname': user.surname,
        'email': user.email,
      });
      await SecureStore.saveUserInfo(userJson);
    } catch (e) {
      print('AuthProvider: Save user info error: $e');
    }
  }

  Future<void> login(String email, String password) async {
    _setLoading(true);
    _error = null;
    try {
      print('AuthProvider: Login attempt for $email');
      final authResponse = await _service.login(email: email, password: password);
      print('AuthProvider: Login response received - Token: ${authResponse.token.length > 20 ? authResponse.token.substring(0, 20) + "..." : authResponse.token}');
      
      if (authResponse.token.isEmpty) {
        print('AuthProvider: Token is empty in response');
        throw Exception('Token alınamadı');
      }
      
      print('AuthProvider: Saving token');
      await SecureStore.saveTokens(
        authResponse.token, 
        refresh: authResponse.refreshToken,
      );
      
      // Kullanıcı bilgilerini kaydet
      _user = authResponse.user;
      await _saveUserInfo(authResponse.user);
      
      _loggedIn = true;
      print('AuthProvider: Login successful');
    } catch (e) {
      print('AuthProvider: Login error: $e');
      _error = e.toString().contains('Exception:') 
          ? e.toString().replaceFirst('Exception: ', '') 
          : 'Giriş başarısız: ${e.toString()}';
      _loggedIn = false;
    } finally {
      _setLoading(false);
      notifyListeners();
    }
  }

  Future<void> register(String name, String email, String password, {String? surname}) async {
    _setLoading(true);
    _error = null;
    try {
      print('AuthProvider: Register attempt for $email');
      final authResponse = await _service.register(
        name: name, 
        email: email, 
        password: password, 
        surname: surname,
      );
      print('AuthProvider: Register response received - Token: ${authResponse.token.length > 20 ? authResponse.token.substring(0, 20) + "..." : authResponse.token}');
      
      if (authResponse.token.isEmpty) {
        throw Exception('Token alınamadı');
      }
      
      await SecureStore.saveTokens(
        authResponse.token, 
        refresh: authResponse.refreshToken,
      );
      
      // Kullanıcı bilgilerini kaydet
      _user = authResponse.user;
      await _saveUserInfo(authResponse.user);
      
      _loggedIn = true;
      print('AuthProvider: Register successful');
    } catch (e) {
      print('AuthProvider: Register error: $e');
      _error = e.toString().contains('Exception:') 
          ? e.toString().replaceFirst('Exception: ', '') 
          : 'Kayıt başarısız: ${e.toString()}';
      _loggedIn = false;
    } finally {
      _setLoading(false);
      notifyListeners();
    }
  }

  Future<void> logout() async {
    _service.logout();
    await SecureStore.clear();
    _user = null;
    _loggedIn = false;
    notifyListeners();
  }

  void _setLoading(bool v) {
    _loading = v;
    notifyListeners();
  }
}

