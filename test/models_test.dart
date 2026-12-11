import 'package:flutter_test/flutter_test.dart';
import 'package:recipe_explorer/models/category.dart';
import 'package:recipe_explorer/models/meal.dart';

void main() {
  group('Category.fromJson', () {
    test('parses all fields', () {
      final category = Category.fromJson({
        'idCategory': '2',
        'strCategory': 'Chicken',
        'strCategoryThumb': 'https://example.com/chicken.png',
        'strCategoryDescription': 'Chicken dishes',
      });
      expect(category.id, '2');
      expect(category.name, 'Chicken');
      expect(category.thumbnail, 'https://example.com/chicken.png');
      expect(category.description, 'Chicken dishes');
    });

    test('null fields become empty strings', () {
      final category = Category.fromJson({'strCategory': null});
      expect(category.name, '');
      expect(category.thumbnail, '');
    });
  });

  group('Meal.fromJson', () {
    test('pairs ingredients with measures and skips blanks/nulls', () {
      final meal = Meal.fromJson({
        'idMeal': '52772',
        'strMeal': 'Teriyaki Chicken Casserole',
        'strCategory': 'Chicken',
        'strArea': 'Japanese',
        'strInstructions': 'Preheat oven...',
        'strMealThumb': 'https://example.com/meal.jpg',
        'strIngredient1': 'soy sauce',
        'strMeasure1': '3/4 cup',
        'strIngredient2': 'water',
        'strMeasure2': '1/2 cup',
        'strIngredient3': '',
        'strMeasure3': '',
        'strIngredient4': null,
        'strMeasure4': null,
        'strIngredient5': '  garlic  ',
        'strMeasure5': null,
      });
      expect(meal.name, 'Teriyaki Chicken Casserole');
      expect(meal.hasDetails, isTrue);
      expect(meal.ingredients.length, 3);
      expect(meal.ingredients[0].label, '3/4 cup soy sauce');
      expect(meal.ingredients[2].name, 'garlic');
      expect(meal.ingredients[2].label, 'garlic');
    });

    test('short filter.php form has no details yet', () {
      final meal = Meal.fromJson({
        'idMeal': '1',
        'strMeal': 'Simple Meal',
        'strMealThumb': 'https://example.com/x.jpg',
      });
      expect(meal.hasDetails, isFalse);
      expect(meal.ingredients, isEmpty);
    });

    test('toJson round-trips through fromJson', () {
      const meal = Meal(
        id: '9',
        name: 'Soup',
        thumbnail: 'https://example.com/soup.jpg',
        category: 'Starter',
        area: 'French',
        instructions: 'Boil.',
        ingredients: [Ingredient(name: 'onion', measure: '1')],
      );
      final restored = Meal.fromJson(meal.toJson());
      expect(restored.id, meal.id);
      expect(restored.name, meal.name);
      expect(restored.ingredients.single.label, '1 onion');
    });
  });
}
