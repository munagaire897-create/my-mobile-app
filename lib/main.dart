import 'package:flutter/material.dart';

import 'models/meal.dart';
import 'screens/home_screen.dart';
import 'services/api_service.dart';

/// Entry point of the Recipe Explorer app.
void main() {
  runApp(const RecipeExplorerApp());
}

/// Root widget: owns the app theme (light/dark) and title.
///
/// The seed colour gives the app its own warm, food-friendly identity
/// instead of the default Flutter look.
class RecipeExplorerApp extends StatefulWidget {
  const RecipeExplorerApp({super.key});

  @override
  State<RecipeExplorerApp> createState() => _RecipeExplorerAppState();
}

class _RecipeExplorerAppState extends State<RecipeExplorerApp> {
  ThemeMode _themeMode = ThemeMode.light;
  final Set<String> _favoriteIds = {};

  bool _isFavorite(String mealId) => _favoriteIds.contains(mealId);

  Future<void> _toggleFavorite(Meal meal) async {
    setState(() {
      if (!_favoriteIds.remove(meal.id)) {
        _favoriteIds.add(meal.id);
      }
    });
  }

  void _toggleTheme() {
    setState(() {
      _themeMode =
          _themeMode == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    });
  }

  ThemeData _theme(Brightness brightness) {
    final scheme = ColorScheme.fromSeed(
      seedColor: const Color(0xFFE65100), // warm orange
      brightness: brightness,
    );
    return ThemeData(
      colorScheme: scheme,
      useMaterial3: true,
      scaffoldBackgroundColor: scheme.surface,
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: scheme.onSurface,
          fontSize: 22,
          fontWeight: FontWeight.bold,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        clipBehavior: Clip.antiAlias,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainerHighest.withAlpha(120),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(28),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Recipe Explorer',
      debugShowCheckedModeBanner: false,
      theme: _theme(Brightness.light),
      darkTheme: _theme(Brightness.dark),
      themeMode: _themeMode,
      home: HomeScreen(
        api: ApiService(),
        isDark: _themeMode == ThemeMode.dark,
        onToggleTheme: _toggleTheme,
        onAboutTap: () {},
        isFavorite: _isFavorite,
        onToggleFavorite: _toggleFavorite,
      ),
    );
  }
}
