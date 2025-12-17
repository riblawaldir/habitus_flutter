import 'package:flutter/foundation.dart';
import '../services/api_service.dart';
import '../models/api_models.dart';

/// ViewModel para gestionar la autenticación
class AuthViewModel extends ChangeNotifier {
  final ApiService _apiService = ApiService();
  
  User? _currentUser;
  bool _isLoading = false;
  String? _errorMessage;
  bool _isLoggedIn = false;

  // Getters
  User? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isLoggedIn => _isLoggedIn;

  /// Verificar si hay una sesión activa al iniciar
  Future<void> checkAuthStatus() async {
    _isLoggedIn = await _apiService.isLoggedIn();
    notifyListeners();
  }

  /// Iniciar sesión
  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final authResponse = await _apiService.login(email, password);
      _currentUser = authResponse.user;
      _isLoggedIn = true;
      _isLoading = false;
      _errorMessage = null;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Error al iniciar sesión: ${e.toString()}';
      _isLoggedIn = false;
      notifyListeners();
      return false;
    }
  }

  /// Registrar nuevo usuario
  Future<bool> register(String email, String password, {String? displayName}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final authResponse = await _apiService.register(
        email,
        password,
        displayName: displayName,
      );
      _currentUser = authResponse.user;
      _isLoggedIn = true;
      _isLoading = false;
      _errorMessage = null;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Error al registrarse: ${e.toString()}';
      _isLoggedIn = false;
      notifyListeners();
      return false;
    }
  }

  /// Cerrar sesión
  Future<void> logout() async {
    await _apiService.logout();
    _currentUser = null;
    _isLoggedIn = false;
    notifyListeners();
  }

  /// Limpiar mensaje de error
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
