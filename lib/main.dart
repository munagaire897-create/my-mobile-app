// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import 'screens/about_screen.dart';
import 'screens/favorites_screen.dart';
import 'screens/home_screen.dart';
import 'screens/search_screen.dart';
import 'services/api_service.dart';
import 'state/favorites_provider.dart';

/// Entry point of the Recipe Explorer app.
void main() {
  runApp(const RecipeExplorerApp());
}

/// Root widget: owns the app theme (light/dark) and title.
///
/// The seed colour gives the app its own warm, food-friendly identity
/// instead of the default Flutter look.
class RecipeExplorerApp extends StatefulWidget {
  const RecipeExplorerApp({super.key, this.api, this.favorites});

  /// Optional overrides, used by widget tests with a fake API.
  final ApiService? api;
  final FavoritesProvider? favorites;

  @override
  State<RecipeExplorerApp> createState() => _RecipeExplorerAppState();
}

class _RecipeExplorerAppState extends State<RecipeExplorerApp> {
  ThemeMode _themeMode = ThemeMode.light;
  late final ApiService _api = widget.api ?? ApiService();
  late final FavoritesProvider _favorites =
      widget.favorites ?? FavoritesProvider();

  @override
  void initState() {
    super.initState();
    _favorites.load();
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
      home: _MainShell(
        api: _api,
        favorites: _favorites,
        isDark: _themeMode == ThemeMode.dark,
        onToggleTheme: _toggleTheme,
      ),
    );
  }
}

/// Bottom-navigation shell with the three main tabs.
/// IndexedStack keeps each tab's state (for example search text)
/// when switching between tabs.
class _MainShell extends StatefulWidget {
  const _MainShell({
    required this.api,
    required this.favorites,
    required this.isDark,
    required this.onToggleTheme,
  });

  final ApiService api;
  final FavoritesProvider favorites;
  final bool isDark;
  final VoidCallback onToggleTheme;

  @override
  State<_MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<_MainShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomeScreen(
        api: widget.api,
        favorites: widget.favorites,
        isDark: widget.isDark,
        onToggleTheme: widget.onToggleTheme,
        onAboutTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const AboutScreen()),
          );
        },
      ),
      SearchScreen(api: widget.api, favorites: widget.favorites),
      FavoritesScreen(api: widget.api, favorites: widget.favorites),
    ];
    return Scaffold(
      body: IndexedStack(index: _index, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (index) => setState(() => _index = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.search_outlined),
            selectedIcon: Icon(Icons.search),
            label: 'Search',
          ),
          NavigationDestination(
            icon: Icon(Icons.favorite_border),
            selectedIcon: Icon(Icons.favorite),
            label: 'Favorites',
          ),
        ],
      ),
    );
  }
}
