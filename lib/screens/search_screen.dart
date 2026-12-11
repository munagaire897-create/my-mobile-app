import 'package:flutter/material.dart';

import '../models/meal.dart';
import '../services/api_service.dart';
import '../widgets/meal_card.dart';
import '../widgets/state_views.dart';
import 'meal_detail_screen.dart';

/// Search tab: type a meal name, see matching meals.
/// Empty input and "no results" are handled with clear messages
/// instead of errors.
class SearchScreen extends StatefulWidget {
  const SearchScreen({
    super.key,
    required this.api,
    required this.isFavorite,
    required this.onToggleFavorite,
  });

  final ApiService api;
  final bool Function(String mealId) isFavorite;
  final Future<void> Function(Meal meal) onToggleFavorite;

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _controller = TextEditingController();
  List<Meal> _results = [];
  bool _loading = false;
  bool _searched = false;
  String? _error;
  String _lastQuery = '';

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _search() async {
    final query = _controller.text.trim();
    if (query.isEmpty) {
      setState(() {
        _results = [];
        _searched = false;
        _error = null;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Type a meal name first, e.g. chicken')),
      );
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
      _lastQuery = query;
    });
    try {
      final results = await widget.api.searchMeals(query);
      if (!mounted) return;
      setState(() {
        _results = results;
        _loading = false;
        _searched = true;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString().replaceFirst('Exception: ', '');
        _loading = false;
        _searched = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Search Recipes')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    textInputAction: TextInputAction.search,
                    onSubmitted: (_) => _search(),
                    decoration: const InputDecoration(
                      hintText: 'Search meals, e.g. chicken',
                      prefixIcon: Icon(Icons.search),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                FilledButton(onPressed: _search, child: const Text('Search')),
              ],
            ),
          ),
          Expanded(child: _buildResults()),
        ],
      ),
    );
  }

  Widget _buildResults() {
    if (_loading) return const LoadingView(message: 'Searching...');
    if (_error != null) return ErrorView(message: _error!, onRetry: _search);
    if (!_searched) {
      return const EmptyView(
        icon: Icons.search,
        title: 'Find a recipe',
        message: 'Type a meal name above and tap Search.',
      );
    }
    if (_results.isEmpty) {
      return EmptyView(
        icon: Icons.search_off,
        title: 'No meals found',
        message: 'Nothing matched "$_lastQuery". Try another name.',
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: _results.length,
      itemBuilder: (context, index) {
        final meal = _results[index];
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
    );
  }
}
