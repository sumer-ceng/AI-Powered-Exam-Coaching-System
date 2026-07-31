import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecureStore {
  static const FlutterSecureStorage _storage = FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
  );

  static const String _accessTokenKey = 'accessToken';
  static const String _refreshTokenKey = 'refreshToken';
  static const String _userInfoKey = 'userInfo';
  static const String _studentIdKey = 'parentStudentId'; // For parent panel

  static Future<void> saveTokens(String accessToken, {String? refresh}) async { 
    await _storage.write(key: _accessTokenKey, value: accessToken);
    if (refresh != null) {
      await _storage.write(key: _refreshTokenKey, value: refresh);
    }
  }

  static Future<String?> getAccessToken() async {
    return await _storage.read(key: _accessTokenKey);
  }

  static Future<String?> getRefreshToken() async {
    return await _storage.read(key: _refreshTokenKey);
  }

  static Future<void> saveUserInfo(String userJson) async {
    await _storage.write(key: _userInfoKey, value: userJson);
  }

  static Future<String?> getUserInfo() async {
    return await _storage.read(key: _userInfoKey);
  }

  static Future<void> saveStudentId(String studentId) async {
    await _storage.write(key: _studentIdKey, value: studentId);
  }

  static Future<String?> getStudentId() async {
    return await _storage.read(key: _studentIdKey);
  }

  static Future<void> clear() async {
    await _storage.deleteAll();
  }
}
