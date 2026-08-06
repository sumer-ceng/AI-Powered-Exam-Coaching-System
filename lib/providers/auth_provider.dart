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
  bool get isParent => (_user?.role ?? '').toLowerCase() == 'parent';
  bool get isTeacher => (_user?.role ?? '').toLowerCase() == 'teacher';
  bool get isSuperAdmin => (_user?.role ?? '').toLowerCase() == 'systemadmin' || (_user?.role ?? '').toLowerCase() == 'superadmin';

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
        'role': user.role, // Save role
        'studentId': user.studentId,
      });
      await SecureStore.saveUserInfo(userJson);
    } catch (e) {
      print('AuthProvider: Save user info error: $e');
    }
  }

  String _mapLoginError(String errorString) {
    var cleanMsg = errorString;
    if (cleanMsg.startsWith('Exception:')) {
      cleanMsg = cleanMsg.replaceFirst('Exception: ', '').replaceFirst('Exception:', '').trim();
    }

    final lower = cleanMsg.toLowerCase();

    // 1. Connection / Socket / Timeout Errors
    if (lower.contains('socketexception') || 
        lower.contains('connection refused') || 
        lower.contains('unreachable') || 
        lower.contains('timed out') || 
        lower.contains('zaman aşımı') || 
        lower.contains('bağlantı hatası') ||
        lower.contains('failed host lookup')) {
      return 'Sunucuya bağlanılamadı. Lütfen internet bağlantınızı kontrol edip tekrar deneyin.';
    }

    // 2. Incorrect credentials / unauthorized
    if (lower.contains('invalid credentials') || 
        lower.contains('invalid username or password') || 
        lower.contains('e-posta veya şifre hatalı') || 
        lower.contains('kullanıcı bulunamadı') || 
        lower.contains('not found') || 
        lower.contains('unauthorized') ||
        lower.contains('invalid email or password') ||
        lower.contains('şifre hatalı') ||
        lower.contains('veli girişi başarısız') ||
        lower.contains('öğretmen girişi başarısız')) {
      return 'Kullanıcı ID\'niz veya şifreniz hatalı. Lütfen bilgilerinizi kontrol edip tekrar deneyin.';
    }

    // 3. Server errors
    if (lower.contains('500') || 
        lower.contains('502') || 
        lower.contains('503') || 
        lower.contains('504') || 
        lower.contains('internal server error') ||
        lower.contains('server error')) {
      return 'Sunucuda geçici bir hata oluştu. Lütfen daha sonra tekrar deneyin.';
    }

    // 4. Missing Token / Auth Issues
    if (lower.contains('token alınamadı') || 
        lower.contains('token is empty')) {
      return 'Kimlik doğrulama başarısız oldu. Lütfen tekrar deneyin.';
    }

    return cleanMsg;
  }

  Future<void> login(String email, String password, {bool asParent = false, bool asTeacher = false, bool asSuperAdmin = false}) async {
    _setLoading(true);
    _error = null;
    try {
      print('AuthProvider: Login attempt for $email');
      
      final authResponse = asSuperAdmin
          ? await _service.superAdminLogin(email: email, password: password)
          : asParent
              ? await _service.parentLogin(email: email, password: password)
              : asTeacher
                  ? await _service.teacherLogin(email: email, password: password)
                  : await _service.login(email: email, password: password);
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
      
      // Backend rolü döndürmüyorsa, flag'lere göre biz set edelim
      if (asSuperAdmin) {
        _user = User(
          id: _user!.id,
          name: _user!.name,
          surname: _user!.surname,
          email: _user!.email,
          role: 'SystemAdmin',
          studentId: _user!.studentId,
        );
      } else if (asParent) {
        _user = User(
          id: _user!.id,
          name: _user!.name,
          surname: _user!.surname,
          email: _user!.email,
          role: 'Parent',
          studentId: _user!.studentId,
        );
      } else if (asTeacher) {
        final backendRole = _user?.role;
        String resolvedRole = 'Teacher';
        if (backendRole != null && backendRole.isNotEmpty) {
          resolvedRole = backendRole;
        } else {
          final emailLower = email.toLowerCase();
          if (emailLower.contains('rehber') || emailLower.contains('counselor')) {
            resolvedRole = 'counselor';
          } else if (emailLower.contains('mudur') || emailLower.contains('principal')) {
            resolvedRole = 'principal';
          }
        }
        _user = User(
          id: _user!.id,
          name: _user!.name,
          surname: _user!.surname,
          email: _user!.email,
          role: resolvedRole,
          studentId: _user!.studentId,
        );
      } else if ((_user?.role ?? '').isEmpty) {
        _user = User(
          id: _user!.id,
          name: _user!.name,
          surname: _user!.surname,
          email: _user!.email,
          role: 'Student', // Default to student
          studentId: _user!.studentId,
        );
      }
      
      await _saveUserInfo(_user!);
      
      _loggedIn = true;
      print('AuthProvider: Login successful');
    } catch (e) {
      print('AuthProvider: Login error: $e');
      _error = _mapLoginError(e.toString());
      _loggedIn = false;
    } finally {
      _setLoading(false);
      notifyListeners();
    }
  }

  Future<void> register(
    String name,
    String email,
    String password, {
    String? surname,
    bool asParent = false,
    bool asTeacher = false,
    int? studentId,
  }) async {
    _setLoading(true);
    _error = null;
    try {
      print('AuthProvider: Register attempt for $email');
      final authResponse = asParent
          ? await _service.parentRegister(
              name: name,
              surname: surname ?? '',
              email: email,
              password: password,
              studentId: studentId ?? 0,
            )
          : asTeacher
              ? await _service.teacherRegister(
                  name: name,
                  surname: surname ?? '',
                  email: email,
                  password: password,
                )
              : await _service.register(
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
      
      // Backend rolü döndürmüyorsa, asParent / asTeacher flag'lerine göre biz set edelim
      if (asParent) {
        _user = User(
          id: _user!.id,
          name: _user!.name,
          surname: _user!.surname,
          email: _user!.email,
          role: 'Parent',
          studentId: _user!.studentId,
        );
      } else if (asTeacher) {
        _user = User(
          id: _user!.id,
          name: _user!.name,
          surname: _user!.surname,
          email: _user!.email,
          role: 'Teacher',
          studentId: _user!.studentId,
        );
      } else if ((_user?.role ?? '').isEmpty) {
        _user = User(
          id: _user!.id,
          name: _user!.name,
          surname: _user!.surname,
          email: _user!.email,
          role: 'Student', // Default to student
          studentId: _user!.studentId,
        );
      }

      await _saveUserInfo(_user!);
      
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

  /// Token'ı yenilemeyi dener (Refresh Token kullanarak)
  Future<bool> tryTokenRefresh() async {
    try {
      final refresh = await SecureStore.getRefreshToken();
      if (refresh == null || refresh.isEmpty) return false;

      final authResponse = await _service.refreshToken(refresh);
      _user = authResponse.user;
      _loggedIn = authResponse.token.isNotEmpty;
      
      if (_loggedIn) {
        await SecureStore.saveTokens(
          authResponse.token,
          refresh: authResponse.refreshToken,
        );
        await _saveUserInfo(authResponse.user);
        notifyListeners();
        return true;
      }
      return false;
    } catch (e) {
      print('AuthProvider: Token refresh failed: $e');
      // Yenileme hatası durumunda oturumu kapat
      await logout();
      return false;
    }
  }
}
