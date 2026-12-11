/// A meal category from TheMealDB, e.g. "Chicken" or "Seafood".
class Category {
  const Category({
    required this.id,
    required this.name,
    required this.thumbnail,
    this.description = '',
  });

  final String id;
  final String name;
  final String thumbnail;
  final String description;

  /// Builds a [Category] from one item of the `categories` JSON list.
  /// Missing or null fields become empty strings so the UI never crashes.
  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: (json['idCategory'] ?? '').toString(),
      name: (json['strCategory'] ?? '').toString(),
      thumbnail: (json['strCategoryThumb'] ?? '').toString(),
      description: (json['strCategoryDescription'] ?? '').toString(),
    );
  }
}
