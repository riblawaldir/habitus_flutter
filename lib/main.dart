import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'viewmodels/habit_viewmodel.dart';
import 'viewmodels/user_viewmodel.dart';
import 'viewmodels/auth_viewmodel.dart';
import 'views/home_view.dart';
import 'views/login_view.dart';

void main() {
  runApp(const HabitusApp());
}

class HabitusApp extends StatelessWidget {
  const HabitusApp({super.key});

  @override
  Widget build(BuildContext context) {
    // MultiProvider para proporcionar múltiples ViewModels a toda la app
    return MultiProvider(
      providers: [
        // ViewModel de autenticación
        ChangeNotifierProvider(create: (_) => AuthViewModel()),
        // ViewModel de hábitos
        ChangeNotifierProvider(create: (_) => HabitViewModel()),
        // ViewModel de usuario
        ChangeNotifierProvider(create: (_) => UserViewModel()),
      ],
      child: Consumer<AuthViewModel>(
        builder: (context, authViewModel, child) {
          return MaterialApp(
            title: 'Habitus+ MVVM + API',
            debugShowCheckedModeBanner: false,
            theme: ThemeData(
              useMaterial3: true,
              colorScheme: ColorScheme.fromSeed(
                seedColor: const Color(0xFFFF5200), // Naranja de HabitusPlus+
                brightness: Brightness.light,
              ),
              scaffoldBackgroundColor: const Color(0xFFF5F5F5),
              appBarTheme: const AppBarTheme(
                centerTitle: true,
                elevation: 0,
                backgroundColor: Colors.white,
                foregroundColor: Color(0xFF333333),
              ),
            ),
            darkTheme: ThemeData(
              useMaterial3: true,
              colorScheme: ColorScheme.fromSeed(
                seedColor: const Color(0xFFFF5200),
                brightness: Brightness.dark,
              ),
              scaffoldBackgroundColor: const Color(0xFF121212),
            ),
            themeMode: ThemeMode.light,
            home: const AppInitializer(),
          );
        },
      ),
    );
  }
}

/// Widget que inicializa la app y carga los datos
class AppInitializer extends StatefulWidget {
  const AppInitializer({super.key});

  @override
  State<AppInitializer> createState() => _AppInitializerState();
}

class _AppInitializerState extends State<AppInitializer> {
  bool _isInitialized = false;
  bool _isLoggedIn = false;

  @override
  void initState() {
    super.initState();
    _initializeApp();
  }

  Future<void> _initializeApp() async {
    // Verificar si hay sesión activa
    final authViewModel = Provider.of<AuthViewModel>(context, listen: false);
    await authViewModel.checkAuthStatus();
    
    setState(() {
      _isLoggedIn = authViewModel.isLoggedIn;
    });

    // Si está logueado, cargar hábitos
    if (_isLoggedIn) {
      final habitViewModel = Provider.of<HabitViewModel>(context, listen: false);
      await habitViewModel.loadHabitsFromApi();
    }

    setState(() {
      _isInitialized = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    // Mostrar splash mientras inicializa
    if (!_isInitialized) {
      return Scaffold(
        body: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                const Color(0xFFFF5200),
                const Color(0xFFFF7A00),
              ],
            ),
          ),
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.2),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: const Center(
                    child: Text(
                      '💪',
                      style: TextStyle(fontSize: 64),
                    ),
                  ),
                ),
                const SizedBox(height: 32),
                const Text(
                  'Habitus+',
                  style: TextStyle(
                    fontSize: 48,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    letterSpacing: 2,
                  ),
                ),
                const SizedBox(height: 32),
                const CircularProgressIndicator(
                  color: Colors.white,
                ),
              ],
            ),
          ),
        ),
      );
    }

    // Si no está logueado, mostrar login
    if (!_isLoggedIn) {
      return const LoginView();
    }

    // Si está logueado, mostrar app con loading de hábitos
    return Consumer<HabitViewModel>(
      builder: (context, habitViewModel, child) {
        // Mostrar loading mientras carga hábitos
        if (habitViewModel.isLoading && habitViewModel.habits.isEmpty) {
          return Scaffold(
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const CircularProgressIndicator(
                    color: Color(0xFFFF5200),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Cargando hábitos...',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        // Mostrar error si hay
        if (habitViewModel.errorMessage != null && habitViewModel.habits.isEmpty) {
          return Scaffold(
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.error_outline,
                      size: 64,
                      color: Colors.red.shade400,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Error al cargar datos',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey.shade800,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      habitViewModel.errorMessage!,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey.shade600,
                      ),
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton.icon(
                      onPressed: () {
                        habitViewModel.loadHabitsFromApi();
                      },
                      icon: const Icon(Icons.refresh),
                      label: const Text('Reintentar'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFFF5200),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 12,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextButton(
                      onPressed: () {
                        // Navegar a HomeView con datos de ejemplo
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const HomeView(),
                          ),
                        );
                      },
                      child: const Text('Continuar sin conexión'),
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        // Mostrar la app principal
        return const HomeView();
      },
    );
  }
}
