import 'package:flutter_test/flutter_test.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:recipe_explorer/main.dart';
import 'package:recipe_explorer/models/category.dart';
import 'package:recipe_explorer/models/meal.dart';
import 'package:recipe_explorer/services/api_service.dart';
import 'package:recipe_explorer/state/favorites_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Fake API returning fixed data, so widget tests need no network.
/// Empty thumbnail URLs make RecipeImage show its fallback icon.
class FakeApiService extends ApiService {
  @override
  Future<List<Category>> fetchCategories() async => const [
        Category(id: '1', name: 'Chicken', thumbnail: ''),
        Category(id: '2', name: 'Seafood', thumbnail: ''),
      ];

  @override
  Future<List<Meal>> fetchMealsByCategory(String category) async => const [
        Meal(id: '10', name: 'Chicken Soup', thumbnail: ''),
      ];

  @override
  Future<Meal> fetchMealById(String id) async => const Meal(
        id: '10',
        name: 'Chicken Soup',
        thumbnail: '',
        category: 'Chicken',
        area: 'American',
        instructions: 'Boil everything together.',
        ingredients: [Ingredient(name: 'chicken', measure: '1 whole')],
      );

  @override
  Future<List<Meal>> searchMeals(String query) async => [];
}

Future<void> pumpApp(WidgetTester tester) async {
  SharedPreferences.setMockInitialValues({});
  final favorites = FavoritesProvider();
  await favorites.load();
  await tester.pumpWidget(
    RecipeExplorerApp(api: FakeApiService(), favorites: favorites),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('home shows categories and bottom navigation', (tester) async {
    await pumpApp(tester);
    expect(find.text('Chicken'), findsOneWidget);
    expect(find.text('Seafood'), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Search'), findsOneWidget);
    expect(find.text('Favorites'), findsOneWidget);
  });

  testWidgets('tapping category then meal opens recipe detail', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.text('Chicken'));
    await tester.pumpAndSettle();
    expect(find.text('Chicken Soup'), findsOneWidget);

    await tester.tap(find.text('Chicken Soup'));
    await tester.pumpAndSettle();
    expect(find.text('Ingredients'), findsOneWidget);
    expect(find.text('1 whole chicken'), findsOneWidget);
    expect(find.text('Boil everything together.'), findsOneWidget);
  });

  testWidgets('search with no matches shows a clear message', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.text('Search'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'zzzz');
    await tester.tap(find.widgetWithText(FilledButton, 'Search'));
    await tester.pumpAndSettle();
    expect(find.text('No meals found'), findsOneWidget);
  });

  testWidgets('favorites tab shows empty state at first', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.text('Favorites'));
    await tester.pumpAndSettle();
    expect(find.text('No favorites yet'), findsOneWidget);
  });
}
