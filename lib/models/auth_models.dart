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

/// Authentication Response Models
class User {
  final String id;
  final String name;
  final String? surname;
  final String email;

  User({
    required this.id,
    required this.name,
    this.surname,
    required this.email,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id']?.toString() ?? json['userId']?.toString() ?? '',
      name: json['name'] ?? '',
      surname: json['surname'],
      email: json['email'] ?? '',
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
    // C# backend camelCase kullanıyor, hem camelCase hem PascalCase destekle
    final token = json['token'] ?? json['Token'] ?? '';
    final userData = json['user'] ?? json['User'];
    
    // userData'yı Map<String, dynamic>'e dönüştür
    Map<String, dynamic> userMap = {};
    if (userData is Map) {
      userMap = userData.map((key, value) => MapEntry(key.toString(), value));
    }
    
    return AuthResponse(
      token: token,
      refreshToken: json['refreshToken'] ?? json['RefreshToken'],
      user: User.fromJson(userMap),
      userId: json['userId']?.toString() ?? json['UserId']?.toString(),
      expiresAt: json['expiresAt'] != null 
          ? DateTime.tryParse(json['expiresAt'].toString())
          : json['ExpiresAt'] != null
              ? DateTime.tryParse(json['ExpiresAt'].toString())
              : null,
    );
  }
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
}

