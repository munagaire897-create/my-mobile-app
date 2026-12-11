import 'package:flutter/material.dart';

import '../models/category.dart';
import '../models/meal.dart';
import '../services/api_service.dart';
import '../state/favorites_provider.dart';
import '../widgets/category_card.dart';
import '../widgets/state_views.dart';
import 'meal_list_screen.dart';
import 'favorites_screen.dart';
import 'search_screen.dart';

/// Home tab: a grid of all meal categories from TheMealDB.
/// Tapping a category opens its meal list.
class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.api,
    required this.favorites,
    required this.onToggleTheme,
    required this.isDark,
    required this.onAboutTap,
  });

  final ApiService api;
  final FavoritesProvider favorites;
  final VoidCallback onToggleTheme;
  final bool isDark;
  final VoidCallback onAboutTap;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Category> _categories = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final categories = await widget.api.fetchCategories();
      if (!mounted) return;
      setState(() {
        _categories = categories;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString().replaceFirst('Exception: ', '');
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Muna's Recipe Explorer"),
        actions: [
          IconButton(
            tooltip: 'My favorites',
            icon: const Icon(Icons.favorite_border),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => FavoritesScreen(
                    api: widget.api,
                    favorites: widget.favorites,
                  ),
                ),
              );
            },
          ),
          IconButton(
            tooltip: 'Search recipes',
            icon: const Icon(Icons.search),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => SearchScreen(
                    api: widget.api,
                    favorites: widget.favorites,
                  ),
                ),
              );
            },
          ),
          IconButton(
            tooltip: 'Toggle dark mode',
            icon: Icon(widget.isDark
                ? Icons.light_mode_outlined
                : Icons.dark_mode_outlined),
            onPressed: widget.onToggleTheme,
          ),
          IconButton(
            tooltip: 'About',
            icon: const Icon(Icons.info_outline),
            onPressed: widget.onAboutTap,
          ),
        ],
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_loading) return const LoadingView(message: 'Loading categories...');
    if (_error != null) return ErrorView(message: _error!, onRetry: _load);
    if (_categories.isEmpty) {
      return const EmptyView(
        icon: Icons.restaurant_menu,
        title: 'No categories',
        message: 'No meal categories were returned. Pull down to try again.',
      );
    }
    return RefreshIndicator(
      onRefresh: _load,
      child: GridView.builder(
        padding: const EdgeInsets.all(16),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 0.95,
        ),
        itemCount: _categories.length,
        itemBuilder: (context, index) {
          final category = _categories[index];
          return CategoryCard(
            category: category,
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => MealListScreen(
                    api: widget.api,
                    category: category,
                    favorites: widget.favorites,
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
