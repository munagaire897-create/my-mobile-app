// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../models/meal.dart';
import '../services/api_service.dart';
import '../state/favorites_provider.dart';
import '../widgets/recipe_image.dart';
import '../widgets/state_views.dart';

/// Full recipe screen: large image, name, category, area, ingredients
/// with measures, instructions, and a heart button for favorites.
///
/// Meals from the category list only contain id/name/thumbnail, so when
/// [Meal.hasDetails] is false this screen first loads the full recipe
/// with `lookup.php`.
class MealDetailScreen extends StatefulWidget {
  const MealDetailScreen({
    super.key,
    required this.api,
    required this.meal,
    required this.favorites,
  });

  final ApiService api;
  final Meal meal;
  final FavoritesProvider favorites;

  @override
  State<MealDetailScreen> createState() => _MealDetailScreenState();
}

class _MealDetailScreenState extends State<MealDetailScreen> {
  Meal? _meal;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (widget.meal.hasDetails) {
      setState(() {
        _meal = widget.meal;
        _loading = false;
      });
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final meal = await widget.api.fetchMealById(widget.meal.id);
      if (!mounted) return;
      setState(() {
        _meal = meal;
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

  Future<void> _toggleFavorite() async {
    final meal = _meal;
    if (meal == null) return;
    await widget.favorites.toggleFavorite(meal);
    if (!mounted) return;
    setState(() {}); // refresh the heart icon
    final saved = widget.favorites.isFavorite(meal.id);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(saved
            ? '${meal.name} saved to favorites'
            : '${meal.name} removed from favorites'),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final meal = _meal;
    final favorite = meal != null && widget.favorites.isFavorite(meal.id);
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.meal.name,
            maxLines: 1, overflow: TextOverflow.ellipsis),
        actions: [
          IconButton(
            tooltip: favorite ? 'Remove from favorites' : 'Save to favorites',
            icon: Icon(
              favorite ? Icons.favorite : Icons.favorite_border,
              color: favorite ? Colors.red : null,
            ),
            onPressed: meal == null ? null : _toggleFavorite,
          ),
        ],
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_loading) return const LoadingView(message: 'Loading recipe...');
    if (_error != null) return ErrorView(message: _error!, onRetry: _load);
    final meal = _meal!;
    final favorite = widget.favorites.isFavorite(meal.id);
    return ListView(
      children: [
        SizedBox(
          height: 280,
          width: double.infinity,
          child: RecipeImage(url: meal.thumbnail),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                meal.name,
                style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  if (meal.category.isNotEmpty)
                    Chip(
                      avatar: const Icon(Icons.restaurant_menu, size: 18),
                      label: Text(meal.category),
                    ),
                  if (meal.area.isNotEmpty)
                    Chip(
                      avatar: const Icon(Icons.public, size: 18),
                      label: Text(meal.area),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: _toggleFavorite,
                icon: Icon(favorite ? Icons.favorite : Icons.favorite_border),
                label: Text(
                    favorite ? 'Remove from favorites' : 'Save to favorites'),
              ),
              const SizedBox(height: 24),
              const Text(
                'Ingredients',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              if (meal.ingredients.isEmpty)
                const Text('No ingredients listed for this recipe.')
              else
                ...meal.ingredients.map(
                  (ingredient) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.check_circle_outline, size: 20),
                        const SizedBox(width: 10),
                        Expanded(child: Text(ingredient.label)),
                      ],
                    ),
                  ),
                ),
              const SizedBox(height: 24),
              const Text(
                'Instructions',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                meal.instructions.trim().isEmpty
                    ? 'No instructions provided.'
                    : meal.instructions.trim(),
                style: const TextStyle(height: 1.5),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ],
    );
  }
}
