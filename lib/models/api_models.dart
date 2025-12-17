/// Modelo para la respuesta de autenticación de la API
class AuthResponse {
  final String token;
  final User user;
  final bool success;
  final String? message;

  AuthResponse({
    required this.token,
    required this.user,
    this.success = true,
    this.message,
  });

  factory AuthResponse.fromJson(Map<String, dynamic> json) {
    return AuthResponse(
      token: json['token'] ?? '',
      user: User.fromJson(json['user'] ?? {}),
      success: json['success'] ?? true,
      message: json['message'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'token': token,
      'user': user.toJson(),
      'success': success,
      'message': message,
    };
  }
}

/// Modelo de Usuario
class User {
  final int id;
  final String email;
  final String? displayName;

  User({
    required this.id,
    required this.email,
    this.displayName,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] ?? json['userId'] ?? 0,
      email: json['email'] ?? '',
      displayName: json['displayName'] ?? json['display_name'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'displayName': displayName,
    };
  }
}

/// Modelo para request de login
class LoginRequest {
  final String email;
  final String password;

  LoginRequest({
    required this.email,
    required this.password,
  });

  Map<String, dynamic> toJson() {
    return {
      'email': email,
      'password': password,
    };
  }
}

/// Modelo para request de registro
class RegisterRequest {
  final String email;
  final String password;
  final String? displayName;

  RegisterRequest({
    required this.email,
    required this.password,
    this.displayName,
  });

  Map<String, dynamic> toJson() {
    return {
      'email': email,
      'password': password,
      'displayName': displayName,
    };
  }
}

/// Modelo para respuesta de hábitos
class HabitsResponse {
  final List<dynamic> habits;
  final bool success;
  final String? message;

  HabitsResponse({
    required this.habits,
    this.success = true,
    this.message,
  });

  factory HabitsResponse.fromJson(Map<String, dynamic> json) {
    return HabitsResponse(
      habits: json['habits'] ?? json['data'] ?? [],
      success: json['success'] ?? true,
      message: json['message'],
    );
  }
}
