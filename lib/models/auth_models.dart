import 'dart:convert';

/// Authentication Request Models
class LoginRequest {
  final String email;
  final String password;

  LoginRequest({
    required this.email,
    required this.password,
  });

  Map<String, dynamic> toJson() => {
        'email': email,
        'password': password,
      };
}

class RegisterRequest {
  final String email;
  final String password;
  final String name;
  final String? surname;

  RegisterRequest({
    required this.email,
    required this.password,
    required this.name,
    this.surname,
  });

  Map<String, dynamic> toJson() => {
        'email': email,
        'password': password,
        'name': name,
        if (surname != null && surname!.isNotEmpty) 'surname': surname,
      };
}

class ParentRegisterRequest {
  final String email;
  final String password;
  final String name;
  final String surname;
  final int studentId;

  ParentRegisterRequest({
    required this.email,
    required this.password,
    required this.name,
    required this.surname,
    required this.studentId,
  });

  Map<String, dynamic> toJson() => {
        'email': email,
        'password': password,
        'name': name,
        'surname': surname,
        'studentId': studentId,
      };
}

class TeacherRegisterRequest {
  final String email;
  final String password;
  final String name;
  final String surname;

  TeacherRegisterRequest({
    required this.email,
    required this.password,
    required this.name,
    required this.surname,
  });

  Map<String, dynamic> toJson() => {
        'email': email,
        'password': password,
        'name': name,
        'surname': surname,
      };
}

/// Authentication Response Models
class User {
  final String id;
  final String name;
  final String? surname;
  final String email;
  final String? role;
  final int? studentId;
  final int? teacherId;

  User({
    required this.id,
    required this.name,
    this.surname,
    required this.email,
    this.role,
    this.studentId,
    this.teacherId,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id']?.toString() ?? json['userId']?.toString() ?? '',
      name: json['name'] ?? '',
      surname: json['surname'],
      email: json['email'] ?? '',
      role: json['role']?.toString(),
      studentId: (json['studentId'] as num?)?.toInt(),
      teacherId: (json['teacherId'] as num?)?.toInt(),
    );
  }

  String get fullName => surname != null && surname!.isNotEmpty 
      ? '$name $surname' 
      : name;
}

class AuthResponse {
  final String token;
  final String? refreshToken;
  final User user;
  final String? userId;
  final DateTime? expiresAt;

  AuthResponse({
    required this.token,
    this.refreshToken,
    required this.user,
    this.userId,
    this.expiresAt,
  });

  factory AuthResponse.fromJson(Map<String, dynamic> json) {
    final token = json['token'] ?? json['Token'] ?? '';
    final refreshToken = json['refreshToken'] ?? json['RefreshToken'];
    final userId = json['userId']?.toString() ?? json['UserId']?.toString();
    
    Map<String, dynamic>? decodedJwt;
    if (token.isNotEmpty) {
      try {
        decodedJwt = _decodeJwtPayload(token);
      } catch (e) {
        print('Error decoding JWT token: $e');
      }
    }

    final rootRole = json['role'] ?? json['Role'] ?? decodedJwt?['role'] ?? decodedJwt?['http://schemas.microsoft.com/ws/2008/06/identity/claims/role'];
    final name = decodedJwt?['name'] ?? 'Kullanıcı';
    final email = decodedJwt?['email'] ?? decodedJwt?['http://schemas.xmlsoap.org/ws/2005/05/identity/claims/emailaddress'] ?? '';

    final userData = json['user'] ?? json['User'];
    final teacherIdVal = (json['teacherId'] as num?)?.toInt() ?? 
                         (userData is Map ? (userData['teacherId'] as num?)?.toInt() : null) ?? 
                         (decodedJwt?['teacherId'] as num?)?.toInt() ?? 
                         int.tryParse(userId ?? decodedJwt?['sub']?.toString() ?? '') ?? 1;

    User user;
    if (userData is Map) {
      final userMap = userData.map((key, value) => MapEntry(key.toString(), value));
      final parsedUser = User.fromJson(userMap);
      user = User(
        id: parsedUser.id.isNotEmpty ? parsedUser.id : (userId ?? decodedJwt?['sub']?.toString() ?? ''),
        name: parsedUser.name.isNotEmpty ? parsedUser.name : name,
        surname: parsedUser.surname,
        email: parsedUser.email.isNotEmpty ? parsedUser.email : email,
        role: parsedUser.role ?? rootRole,
        studentId: parsedUser.studentId,
        teacherId: parsedUser.teacherId ?? teacherIdVal,
      );
    } else {
      user = User(
        id: userId ?? decodedJwt?['sub']?.toString() ?? '',
        name: name,
        surname: '',
        email: email,
        role: rootRole,
        teacherId: teacherIdVal,
      );
    }

    return AuthResponse(
      token: token,
      refreshToken: refreshToken,
      user: user,
      userId: userId,
      expiresAt: json['expiresAt'] != null 
          ? DateTime.tryParse(json['expiresAt'].toString())
          : json['ExpiresAt'] != null
              ? DateTime.tryParse(json['ExpiresAt'].toString())
              : null,
    );
  }
}

Map<String, dynamic> _decodeJwtPayload(String token) {
  final parts = token.split('.');
  if (parts.length != 3) {
    throw Exception('Invalid token format');
  }
  
  var payload = parts[1];
  var normalized = base64Url.normalize(payload);
  var decoded = utf8.decode(base64Url.decode(normalized));
  return jsonDecode(decoded) as Map<String, dynamic>;
}

/// API Error Model
class ApiError {
  final String message;
  final int? statusCode;
  final Map<String, dynamic>? errors;

  ApiError({
    required this.message,
    this.statusCode,
    this.errors,
  });

  factory ApiError.fromJson(Map<String, dynamic> json, int statusCode) {
    return ApiError(
      message: json['message'] ?? json['Message'] ?? 'Bir hata oluştu',
      statusCode: statusCode,
      errors: json['errors'] ?? json['Errors'],
    );
  }

  factory ApiError.fromString(String message, int? statusCode) {
    return ApiError(
      message: message,
      statusCode: statusCode,
    );
  }

  @override
  String toString() => message;
}
