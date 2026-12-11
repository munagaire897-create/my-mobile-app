import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/meal.dart';

/// Holds the user's favorite meals and saves them on the device with
/// SharedPreferences, so favorites are still there after the app is
/// closed and opened again.
///
/// Each favorite is stored as one JSON string (the same shape the API
/// returns), which means the Favorites screen can show meals even
/// without an internet connection.
class FavoritesProvider extends ChangeNotifier {
  static const String _storageKey = 'favorite_meals';

  final List<Meal> _favorites = [];
  bool _loaded = false;

  List<Meal> get favorites => List.unmodifiable(_favorites);
  bool get loaded => _loaded;

  bool isFavorite(String mealId) => _favorites.any((meal) => meal.id == mealId);

  /// Loads saved favorites from SharedPreferences. Called once when
  /// the app starts.
  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getStringList(_storageKey) ?? [];
    _favorites
      ..clear()
      ..addAll(saved.map((text) {
        final decoded = jsonDecode(text);
        return Meal.fromJson(decoded as Map<String, dynamic>);
      }));
    _loaded = true;
    notifyListeners();
  }

  /// Adds [meal] to favorites, or removes it if it is already saved.
  /// The updated list is written back to SharedPreferences immediately.
  Future<void> toggleFavorite(Meal meal) async {
    if (isFavorite(meal.id)) {
      _favorites.removeWhere((saved) => saved.id == meal.id);
    } else {
      _favorites.add(meal);
    }
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      _storageKey,
      _favorites.map((saved) => jsonEncode(saved.toJson())).toList(),
    );
  }
}
