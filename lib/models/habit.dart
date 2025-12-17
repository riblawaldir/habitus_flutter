class Habit {
  final String id;
  final String title;
  final String category;
  final String icon;
  bool isCompleted;
  int streak;
  int points;
  final int? userId; // ID del usuario (para API)

  Habit({
    required this.id,
    required this.title,
    required this.category,
    required this.icon,
    this.isCompleted = false,
    this.streak = 0,
    this.points = 10,
    this.userId,
  });

  void toggleComplete() {
    isCompleted = !isCompleted;
    if (isCompleted) {
      streak++;
    }
  }

  // Serialización para la API
  factory Habit.fromJson(Map<String, dynamic> json) {
    return Habit(
      id: json['id']?.toString() ?? '',
      title: json['title'] ?? '',
      category: json['category'] ?? '',
      icon: json['type']?.toString().toLowerCase() ?? 'demo',
      isCompleted: json['completed'] ?? false,
      streak: json['streakCount'] ?? 0,
      points: json['points'] ?? 10,
      userId: json['userId'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': int.tryParse(id) ?? 0,
      'title': title,
      'goal': category,
      'category': category,
      'type': icon.toUpperCase(),
      'completed': isCompleted,
      'streakCount': streak,
      'points': points,
      'userId': userId,
    };
  }

  // Método para obtener el emoji del ícono
  String getIconEmoji() {
    switch (icon) {
      case 'exercise':
        return '💪';
      case 'read':
        return '📚';
      case 'meditate':
        return '🧘';
      case 'water':
        return '💧';
      case 'walk':
        return '🚶';
      case 'gym':
        return '🏋️';
      case 'vitamins':
        return '💊';
      case 'journaling':
        return '📝';
      case 'sleep':
        return '😴';
      case 'english':
        return '🇬🇧';
      case 'coding':
        return '💻';
      default:
        return '✅';
    }
  }
}
