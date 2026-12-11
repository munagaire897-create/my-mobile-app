import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:recipe_explorer/services/api_service.dart';

ApiService serviceReturning(String body, {int status = 200}) {
  return ApiService(
    client: MockClient((request) async => http.Response(body, status)),
  );
}

void main() {
  group('ApiService', () {
    test('fetchCategories parses the categories list', () async {
      final api = serviceReturning(jsonEncode({
        'categories': [
          {
            'idCategory': '1',
            'strCategory': 'Beef',
            'strCategoryThumb': 'https://example.com/beef.png',
            'strCategoryDescription': 'Beef dishes',
          },
        ],
      }));
      final categories = await api.fetchCategories();
      expect(categories.single.name, 'Beef');
    });

    test('searchMeals returns empty list when meals is null', () async {
      final api = serviceReturning('{"meals": null}');
      expect(await api.searchMeals('zzzz'), isEmpty);
    });

    test('fetchMealsByCategory parses short meal form', () async {
      final api = serviceReturning(jsonEncode({
        'meals': [
          {
            'idMeal': '1',
            'strMeal': 'Fish Pie',
            'strMealThumb': 'https://example.com/fish.jpg',
          },
        ],
      }));
      final meals = await api.fetchMealsByCategory('Seafood');
      expect(meals.single.name, 'Fish Pie');
      expect(meals.single.hasDetails, isFalse);
    });

    test('non-200 status throws a readable exception', () async {
      final api = serviceReturning('Server error', status: 500);
      expect(api.fetchCategories(), throwsA(isA<Exception>()));
    });

    test('network failure throws a readable exception', () async {
      final api = ApiService(
        client: MockClient((request) async => throw Exception('no net')),
      );
      expect(api.searchMeals('chicken'), throwsA(isA<Exception>()));
    });
  });
}
