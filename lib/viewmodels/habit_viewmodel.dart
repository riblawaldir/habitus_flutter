import 'package:flutter/foundation.dart';
import '../models/habit.dart';
import '../services/api_service.dart';

/// ViewModel para gestionar el estado de los hábitos
/// Implementa ChangeNotifier para notificar cambios a la UI
/// AHORA CON INTEGRACIÓN DE API
class HabitViewModel extends ChangeNotifier {
  final ApiService _apiService = ApiService();
  
  // Lista privada de hábitos
  List<Habit> _habits = [];
  
  // Estados de carga y error
  bool _isLoading = false;
  String? _errorMessage;
  
  // Getters públicos
  List<Habit> get habits => List.unmodifiable(_habits);
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // Getter para hábitos completados
  List<Habit> get completedHabits => _habits.where((h) => h.isCompleted).toList();

  // Getter para hábitos pendientes
  List<Habit> get pendingHabits => _habits.where((h) => !h.isCompleted).toList();

  // Getter para total de puntos
  int get totalPoints {
    return _habits
        .where((h) => h.isCompleted)
        .fold(0, (sum, h) => sum + h.points);
  }

  // Getter para racha máxima
  int get maxStreak {
    if (_habits.isEmpty) return 0;
    return _habits.map((h) => h.streak).reduce((a, b) => a > b ? a : b);
  }

  // Getter para porcentaje de completado
  int get completionPercentage {
    if (_habits.isEmpty) return 0;
    return ((completedHabits.length / _habits.length) * 100).toInt();
  }

  // Getter para cantidad de hábitos pendientes
  int get pendingCount => pendingHabits.length;

  /// Cargar hábitos desde la API
  Future<void> loadHabitsFromApi() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _habits = await _apiService.getHabits();
      _isLoading = false;
      _errorMessage = null;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Error al cargar hábitos: ${e.toString()}';
      notifyListeners();
      
      // Si falla, cargar hábitos de ejemplo (fallback)
      _loadDemoHabits();
    }
  }

  /// Cargar hábitos de ejemplo (fallback cuando no hay conexión)
  void _loadDemoHabits() {
    _habits = [
      Habit(
        id: '1',
        title: 'Hacer Ejercicio',
        category: 'Salud',
        icon: 'exercise',
        streak: 5,
      ),
      Habit(
        id: '2',
        title: 'Leer 30 minutos',
        category: 'Educación',
        icon: 'read',
        streak: 3,
      ),
    ];
    notifyListeners();
  }

  /// Alternar el estado de completado de un hábito
  Future<void> toggleHabitCompletion(String habitId) async {
    final index = _habits.indexWhere((h) => h.id == habitId);
    if (index == -1) return;

    // Actualizar localmente primero (optimistic update)
    _habits[index].toggleComplete();
    notifyListeners();

    // Intentar sincronizar con la API
    try {
      await _apiService.updateHabit(habitId, _habits[index]);
    } catch (e) {
      // Si falla, revertir el cambio
      _habits[index].toggleComplete();
      _errorMessage = 'Error al actualizar hábito: ${e.toString()}';
      notifyListeners();
    }
  }

  /// Agregar un nuevo hábito
  Future<void> addHabit(Habit habit) async {
    _isLoading = true;
    notifyListeners();

    try {
      final createdHabit = await _apiService.createHabit(habit);
      _habits.add(createdHabit);
      _isLoading = false;
      _errorMessage = null;
      notifyListeners();
    } catch (e) {
      // Si falla la API, agregar localmente de todas formas
      _habits.add(habit);
      _isLoading = false;
      _errorMessage = 'Hábito agregado localmente (sin conexión)';
      notifyListeners();
      
      // Limpiar error después de 2 segundos
      Future.delayed(const Duration(seconds: 2), () {
        _errorMessage = null;
        notifyListeners();
      });
    }
  }

  /// Eliminar un hábito por ID
  Future<void> removeHabit(String habitId) async {
    _isLoading = true;
    notifyListeners();

    try {
      await _apiService.deleteHabit(habitId);
      _habits.removeWhere((h) => h.id == habitId);
      _isLoading = false;
      _errorMessage = null;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Error al eliminar hábito: ${e.toString()}';
      notifyListeners();
    }
  }

  /// Actualizar un hábito existente
  Future<void> updateHabit(Habit updatedHabit) async {
    final index = _habits.indexWhere((h) => h.id == updatedHabit.id);
    if (index == -1) return;

    _isLoading = true;
    notifyListeners();

    try {
      final updated = await _apiService.updateHabit(updatedHabit.id, updatedHabit);
      _habits[index] = updated;
      _isLoading = false;
      _errorMessage = null;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Error al actualizar hábito: ${e.toString()}';
      notifyListeners();
    }
  }

  /// Obtener un hábito por ID
  Habit? getHabitById(String habitId) {
    try {
      return _habits.firstWhere((h) => h.id == habitId);
    } catch (e) {
      return null;
    }
  }

  /// Resetear todos los hábitos (marcar como no completados)
  void resetAllHabits() {
    for (var habit in _habits) {
      habit.isCompleted = false;
    }
    notifyListeners();
  }

  /// Sincronizar hábitos con la API
  Future<void> syncHabits() async {
    _isLoading = true;
    notifyListeners();

    try {
      final syncedHabits = await _apiService.syncHabits(_habits);
      _habits = syncedHabits;
      _isLoading = false;
      _errorMessage = null;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Error al sincronizar hábitos: ${e.toString()}';
      notifyListeners();
    }
  }

  /// Limpiar mensaje de error
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  /// Obtener estadísticas generales
  Map<String, dynamic> getStats() {
    return {
      'totalHabits': _habits.length,
      'completedHabits': completedHabits.length,
      'pendingHabits': pendingHabits.length,
      'totalPoints': totalPoints,
      'maxStreak': maxStreak,
      'completionPercentage': completionPercentage,
    };
  }
}
