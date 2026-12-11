// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../services/api_service.dart';
import '../state/favorites_provider.dart';
import '../widgets/meal_card.dart';
import '../widgets/state_views.dart';
import 'meal_detail_screen.dart';

/// Favorites tab: meals the user saved with the heart button.
/// The list comes from [FavoritesProvider], which persists it with
/// SharedPreferences, so it survives closing and reopening the app.
class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({
    super.key,
    required this.api,
    required this.favorites,
  });

  final ApiService api;
  final FavoritesProvider favorites;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Favorites')),
      body: AnimatedBuilder(
        animation: favorites,
        builder: (context, _) {
          if (!favorites.loaded) {
            return const LoadingView(message: 'Loading favorites...');
          }
          final meals = favorites.favorites;
          if (meals.isEmpty) {
            return const EmptyView(
              icon: Icons.favorite_border,
              title: 'No favorites yet',
              message: 'Open a recipe and tap the heart to save it here.',
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.symmetric(vertical: 8),
            itemCount: meals.length,
            itemBuilder: (context, index) {
              final meal = meals[index];
              return MealCard(
                meal: meal,
                trailing: IconButton(
                  tooltip: 'Remove from favorites',
                  icon: const Icon(Icons.favorite, color: Colors.red),
                  onPressed: () => favorites.toggleFavorite(meal),
                ),
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => MealDetailScreen(
                        api: api,
                        meal: meal,
                        favorites: favorites,
                      ),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
