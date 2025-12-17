import 'package:flutter/foundation.dart';

/// ViewModel para gestionar el estado del usuario
class UserViewModel extends ChangeNotifier {
  String _userName = 'Usuario';
  String _userEmail = 'usuario@habitus.com';
  String _userAvatar = '👤';
  int _totalPointsEarned = 0;

  // Getters
  String get userName => _userName;
  String get userEmail => _userEmail;
  String get userAvatar => _userAvatar;
  int get totalPointsEarned => _totalPointsEarned;

  /// Actualizar nombre de usuario
  void updateUserName(String name) {
    _userName = name;
    notifyListeners();
  }

  /// Actualizar email de usuario
  void updateUserEmail(String email) {
    _userEmail = email;
    notifyListeners();
  }

  /// Actualizar avatar de usuario
  void updateUserAvatar(String avatar) {
    _userAvatar = avatar;
    notifyListeners();
  }

  /// Agregar puntos al total acumulado
  void addPoints(int points) {
    _totalPointsEarned += points;
    notifyListeners();
  }

  /// Resetear puntos totales
  void resetPoints() {
    _totalPointsEarned = 0;
    notifyListeners();
  }

  /// Cerrar sesión (resetear datos)
  void logout() {
    _userName = 'Usuario';
    _userEmail = 'usuario@habitus.com';
    _userAvatar = '👤';
    _totalPointsEarned = 0;
    notifyListeners();
  }
}
