/// One ingredient line of a recipe, e.g. measure "3/4 cup", name "soy sauce".
class Ingredient {
  const Ingredient({required this.name, required this.measure});

  final String name;
  final String measure;

  /// Display text such as "3/4 cup soy sauce" (measure may be empty).
  String get label => measure.isEmpty ? name : '$measure $name';
}

/// A meal from TheMealDB.
///
/// The same class is used for the short form returned by `filter.php`
/// (only id, name and thumbnail) and the full form returned by
/// `lookup.php` / `search.php` (category, area, instructions, ingredients).
class Meal {
  const Meal({
    required this.id,
    required this.name,
    required this.thumbnail,
    this.category = '',
    this.area = '',
    this.instructions = '',
    this.youtubeUrl = '',
    this.ingredients = const [],
  });

  final String id;
  final String name;
  final String thumbnail;
  final String category;
  final String area;
  final String instructions;
  final String youtubeUrl;
  final List<Ingredient> ingredients;

  /// True when this object already contains the full recipe details,
  /// so the detail screen does not need another API call.
  bool get hasDetails => instructions.trim().isNotEmpty;

  factory Meal.fromJson(Map<String, dynamic> json) {
    // Ingredients arrive as 20 separate field pairs
    // (strIngredient1/strMeasure1 ... strIngredient20/strMeasure20).
    // Unused pairs are empty strings or null, so skip those.
    final ingredients = <Ingredient>[];
    for (var i = 1; i <= 20; i++) {
      final name = (json['strIngredient$i'] ?? '').toString().trim();
      final measure = (json['strMeasure$i'] ?? '').toString().trim();
      if (name.isNotEmpty) {
        ingredients.add(Ingredient(name: name, measure: measure));
      }
    }
    return Meal(
      id: (json['idMeal'] ?? '').toString(),
      name: (json['strMeal'] ?? '').toString(),
      thumbnail: (json['strMealThumb'] ?? '').toString(),
      category: (json['strCategory'] ?? '').toString(),
      area: (json['strArea'] ?? '').toString(),
      instructions: (json['strInstructions'] ?? '').toString(),
      youtubeUrl: (json['strYoutube'] ?? '').toString(),
      ingredients: ingredients,
    );
  }

  /// Converts back to the TheMealDB JSON shape. This is how a favorite
  /// meal is stored as text in SharedPreferences.
  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{
      'idMeal': id,
      'strMeal': name,
      'strMealThumb': thumbnail,
      'strCategory': category,
      'strArea': area,
      'strInstructions': instructions,
      'strYoutube': youtubeUrl,
    };
    for (var i = 0; i < ingredients.length && i < 20; i++) {
      json['strIngredient${i + 1}'] = ingredients[i].name;
      json['strMeasure${i + 1}'] = ingredients[i].measure;
    }
    return json;
  }
}
