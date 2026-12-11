import 'package:flutter/material.dart';

import '../models/category.dart';
import '../models/meal.dart';
import '../services/api_service.dart';
import '../widgets/meal_card.dart';
import '../widgets/state_views.dart';
import 'meal_detail_screen.dart';

/// Shows the meals inside one category. Tapping a meal opens its
/// detail screen.
class MealListScreen extends StatefulWidget {
  const MealListScreen({
    super.key,
    required this.api,
    required this.category,
    required this.isFavorite,
    required this.onToggleFavorite,
  });

  final ApiService api;
  final Category category;
  final bool Function(String mealId) isFavorite;
  final Future<void> Function(Meal meal) onToggleFavorite;

  @override
  State<MealListScreen> createState() => _MealListScreenState();
}

class _MealListScreenState extends State<MealListScreen> {
  List<Meal> _meals = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final meals = await widget.api.fetchMealsByCategory(widget.category.name);
      if (!mounted) return;
      setState(() {
        _meals = meals;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString().replaceFirst('Exception: ', '');
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.category.name)),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_loading) {
      return LoadingView(message: 'Loading ${widget.category.name} meals...');
    }
    if (_error != null) return ErrorView(message: _error!, onRetry: _load);
    if (_meals.isEmpty) {
      return EmptyView(
        icon: Icons.no_meals_outlined,
        title: 'No meals found',
        message: 'There are no ${widget.category.name} meals to show.',
      );
    }
    return RefreshIndicator(
      onRefresh: _load,
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(vertical: 8),
        itemCount: _meals.length,
        itemBuilder: (context, index) {
          final meal = _meals[index];
          return MealCard(
            meal: meal,
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => MealDetailScreen(
                    api: widget.api,
                    meal: meal,
                    isFavorite: widget.isFavorite,
                    onToggleFavorite: widget.onToggleFavorite,
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
