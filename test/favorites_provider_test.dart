import 'package:flutter_test/flutter_test.dart';
import 'package:recipe_explorer/models/meal.dart';
import 'package:recipe_explorer/state/favorites_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

const meal = Meal(
  id: '52772',
  name: 'Teriyaki Chicken Casserole',
  thumbnail: 'https://example.com/meal.jpg',
  category: 'Chicken',
  area: 'Japanese',
  instructions: 'Cook it.',
  ingredients: [Ingredient(name: 'soy sauce', measure: '3/4 cup')],
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('FavoritesProvider', () {
    test('toggle adds then removes a favorite', () async {
      SharedPreferences.setMockInitialValues({});
      final provider = FavoritesProvider();
      await provider.load();
      expect(provider.favorites, isEmpty);

      await provider.toggleFavorite(meal);
      expect(provider.isFavorite(meal.id), isTrue);
      expect(provider.favorites.single.name, meal.name);

      await provider.toggleFavorite(meal);
      expect(provider.isFavorite(meal.id), isFalse);
      expect(provider.favorites, isEmpty);
    });

    test('favorites persist across provider instances (app restart)', () async {
      SharedPreferences.setMockInitialValues({});
      final first = FavoritesProvider();
      await first.load();
      await first.toggleFavorite(meal);

      // A new provider reading the same storage simulates reopening
      // the app: the favorite must still be there.
      final second = FavoritesProvider();
      await second.load();
      expect(second.favorites.length, 1);
      expect(second.favorites.single.id, meal.id);
      expect(second.favorites.single.ingredients.single.label,
          '3/4 cup soy sauce');
    });
  });
}
