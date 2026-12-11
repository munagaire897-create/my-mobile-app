import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/category.dart';
import '../models/meal.dart';

/// All TheMealDB network calls live in this one class, so widgets only
/// ask for Dart objects (Category / Meal) and never touch raw JSON.
///
/// The [http.Client] can be injected, which lets tests use a fake client
/// instead of the real network.
class ApiService {
  ApiService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  /// Base URL includes the free public test key "1".
  static const String baseUrl = 'https://www.themealdb.com/api/json/v1/1';

  /// GETs [path], checks the status code, and decodes the JSON body.
  /// Throws a readable [Exception] on any failure; screens catch it and
  /// show an error message with a Retry button.
  Future<Map<String, dynamic>> _getJson(String path) async {
    final http.Response response;
    try {
      response = await _client
          .get(Uri.parse('$baseUrl$path'))
          .timeout(const Duration(seconds: 20));
    } catch (_) {
      throw Exception('Could not reach the recipe server. '
          'Check your internet connection and try again.');
    }
    if (response.statusCode != 200) {
      throw Exception(
          'The recipe server returned an error (${response.statusCode}).');
    }
    final decoded = jsonDecode(response.body);
    if (decoded is! Map<String, dynamic>) {
      throw Exception('Unexpected response from the recipe server.');
    }
    return decoded;
  }

  /// Converts the `meals` value of a response into a list of [Meal].
  /// TheMealDB returns {"meals": null} when nothing matches, so null
  /// must become an empty list instead of crashing.
  List<Meal> _mealsFrom(Map<String, dynamic> data) {
    final list = data['meals'];
    if (list is! List) return [];
    return list.whereType<Map<String, dynamic>>().map(Meal.fromJson).toList();
  }

  /// All meal categories for the Home grid.
  Future<List<Category>> fetchCategories() async {
    final data = await _getJson('/categories.php');
    final list = data['categories'];
    if (list is! List) return [];
    return list
        .whereType<Map<String, dynamic>>()
        .map(Category.fromJson)
        .toList();
  }

  /// Meals in one category (short form: id, name, thumbnail).
  Future<List<Meal>> fetchMealsByCategory(String category) async {
    final query = Uri.encodeQueryComponent(category);
    return _mealsFrom(await _getJson('/filter.php?c=$query'));
  }

  /// Full recipe details for one meal id.
  Future<Meal> fetchMealById(String id) async {
    final meals = _mealsFrom(await _getJson('/lookup.php?i=$id'));
    if (meals.isEmpty) {
      throw Exception('This recipe could not be found.');
    }
    return meals.first;
  }

  /// Search meals by name. Returns an empty list when nothing matches.
  Future<List<Meal>> searchMeals(String query) async {
    final encoded = Uri.encodeQueryComponent(query.trim());
    return _mealsFrom(await _getJson('/search.php?s=$encoded'));
  }

  /// One random meal (optional extension).
  Future<Meal> fetchRandomMeal() async {
    final meals = _mealsFrom(await _getJson('/random.php'));
    if (meals.isEmpty) {
      throw Exception('Could not load a random recipe.');
    }
    return meals.first;
  }
}
