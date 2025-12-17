import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/habit.dart';
import '../models/api_models.dart';

/// Servicio para consumir la API de HabitusPlus+
/// Implementa todas las llamadas HTTP necesarias
class ApiService {
  // URL base de la API (igual que en el proyecto Android)
  static const String baseUrl = 'http://habitusplus.somee.com/api/v1';
  
  String? _authToken;

  /// Obtiene el token de autenticación guardado
  Future<String?> getAuthToken() async {
    if (_authToken != null) return _authToken;
    
    final prefs = await SharedPreferences.getInstance();
    _authToken = prefs.getString('auth_token');
    return _authToken;
  }

  /// Guarda el token de autenticación
  Future<void> saveAuthToken(String token) async {
    _authToken = token;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('auth_token', token);
  }

  /// Elimina el token de autenticación (logout)
  Future<void> clearAuthToken() async {
    _authToken = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
  }

  /// Headers comunes para todas las peticiones
  Future<Map<String, String>> _getHeaders() async {
    final token = await getAuthToken();
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  // ==================== AUTH ENDPOINTS ====================

  /// POST /auth/login
  Future<AuthResponse> login(String email, String password) async {
    final url = Uri.parse('$baseUrl/auth/login');
    final body = LoginRequest(email: email, password: password).toJson();

    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(body),
    );

    if (response.statusCode == 200) {
      final authResponse = AuthResponse.fromJson(jsonDecode(response.body));
      await saveAuthToken(authResponse.token);
      return authResponse;
    } else {
      throw Exception('Error al iniciar sesión: ${response.body}');
    }
  }

  /// POST /auth/register
  Future<AuthResponse> register(String email, String password, {String? displayName}) async {
    final url = Uri.parse('$baseUrl/auth/register');
    final body = RegisterRequest(
      email: email,
      password: password,
      displayName: displayName,
    ).toJson();

    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(body),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      final authResponse = AuthResponse.fromJson(jsonDecode(response.body));
      await saveAuthToken(authResponse.token);
      return authResponse;
    } else {
      throw Exception('Error al registrarse: ${response.body}');
    }
  }

  // ==================== HABIT ENDPOINTS ====================

  /// GET /habits - Obtiene todos los hábitos del usuario
  Future<List<Habit>> getHabits() async {
    final url = Uri.parse('$baseUrl/habits');
    final headers = await _getHeaders();

    final response = await http.get(url, headers: headers);

    if (response.statusCode == 200) {
      final jsonData = jsonDecode(response.body);
      
      // La API puede devolver directamente un array o un objeto con 'habits'
      List<dynamic> habitsJson;
      if (jsonData is List) {
        habitsJson = jsonData;
      } else if (jsonData is Map && jsonData.containsKey('habits')) {
        habitsJson = jsonData['habits'];
      } else if (jsonData is Map && jsonData.containsKey('data')) {
        habitsJson = jsonData['data'];
      } else {
        habitsJson = [];
      }

      return habitsJson.map((json) => Habit.fromJson(json)).toList();
    } else if (response.statusCode == 401) {
      throw Exception('No autorizado. Por favor inicia sesión.');
    } else {
      throw Exception('Error al obtener hábitos: ${response.body}');
    }
  }

  /// POST /habits - Crea un nuevo hábito
  Future<Habit> createHabit(Habit habit) async {
    final url = Uri.parse('$baseUrl/habits');
    final headers = await _getHeaders();

    final response = await http.post(
      url,
      headers: headers,
      body: jsonEncode(habit.toJson()),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      return Habit.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Error al crear hábito: ${response.body}');
    }
  }

  /// PUT /habits/{id} - Actualiza un hábito existente
  Future<Habit> updateHabit(String id, Habit habit) async {
    final url = Uri.parse('$baseUrl/habits/$id');
    final headers = await _getHeaders();

    final response = await http.put(
      url,
      headers: headers,
      body: jsonEncode(habit.toJson()),
    );

    if (response.statusCode == 200) {
      return Habit.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Error al actualizar hábito: ${response.body}');
    }
  }

  /// DELETE /habits/{id} - Elimina un hábito
  Future<void> deleteHabit(String id) async {
    final url = Uri.parse('$baseUrl/habits/$id');
    final headers = await _getHeaders();

    final response = await http.delete(url, headers: headers);

    if (response.statusCode != 200 && response.statusCode != 204) {
      throw Exception('Error al eliminar hábito: ${response.body}');
    }
  }

  /// POST /habits/sync - Sincroniza múltiples hábitos
  Future<List<Habit>> syncHabits(List<Habit> habits) async {
    final url = Uri.parse('$baseUrl/habits/sync');
    final headers = await _getHeaders();

    final body = habits.map((h) => h.toJson()).toList();

    final response = await http.post(
      url,
      headers: headers,
      body: jsonEncode(body),
    );

    if (response.statusCode == 200) {
      final jsonData = jsonDecode(response.body);
      final habitsJson = jsonData['habits'] ?? jsonData['data'] ?? [];
      return (habitsJson as List).map((json) => Habit.fromJson(json)).toList();
    } else {
      throw Exception('Error al sincronizar hábitos: ${response.body}');
    }
  }

  // ==================== USER ENDPOINTS ====================

  /// GET /users/{id} - Obtiene datos del usuario
  Future<User> getUserById(int userId) async {
    final url = Uri.parse('$baseUrl/users/$userId');
    final headers = await _getHeaders();

    final response = await http.get(url, headers: headers);

    if (response.statusCode == 200) {
      return User.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Error al obtener usuario: ${response.body}');
    }
  }

  /// GET /users/{id}/stats - Obtiene estadísticas del usuario
  Future<Map<String, dynamic>> getUserStats(int userId) async {
    final url = Uri.parse('$baseUrl/users/$userId/stats');
    final headers = await _getHeaders();

    final response = await http.get(url, headers: headers);

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Error al obtener estadísticas: ${response.body}');
    }
  }

  /// GET /users/by-email/{email} - Obtiene usuario por email con estadísticas
  Future<Map<String, dynamic>> getUserByEmail(String email) async {
    final url = Uri.parse('$baseUrl/users/by-email/$email');
    final headers = await _getHeaders();

    final response = await http.get(url, headers: headers);

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Error al obtener usuario por email: ${response.body}');
    }
  }

  // ==================== SCORE ENDPOINTS ====================

  /// POST /scores - Crear/actualizar puntuación
  Future<Map<String, dynamic>> createScore(Map<String, dynamic> scoreData) async {
    final url = Uri.parse('$baseUrl/scores');
    final headers = await _getHeaders();

    final response = await http.post(
      url,
      headers: headers,
      body: jsonEncode(scoreData),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Error al crear score: ${response.body}');
    }
  }

  // ==================== HELPER METHODS ====================

  /// Verifica si hay una sesión activa
  Future<bool> isLoggedIn() async {
    final token = await getAuthToken();
    return token != null && token.isNotEmpty;
  }

  /// Cierra la sesión del usuario
  Future<void> logout() async {
    await clearAuthToken();
  }
}
