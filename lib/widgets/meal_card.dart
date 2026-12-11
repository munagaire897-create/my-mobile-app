// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../models/meal.dart';
import 'recipe_image.dart';

/// One row in a meal list: thumbnail, name, and optional subtitle
/// (category / area) when those details are known.
class MealCard extends StatelessWidget {
  const MealCard(
      {super.key, required this.meal, required this.onTap, this.trailing});

  final Meal meal;
  final VoidCallback onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final subtitle = [
      if (meal.category.isNotEmpty) meal.category,
      if (meal.area.isNotEmpty) meal.area,
    ].join(' • ');
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: ListTile(
        contentPadding: const EdgeInsets.all(8),
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: SizedBox(
            width: 64,
            height: 64,
            child: RecipeImage(url: meal.thumbnail),
          ),
        ),
        title: Text(
          meal.name,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: subtitle.isEmpty ? null : Text(subtitle),
        trailing: trailing ?? const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}
