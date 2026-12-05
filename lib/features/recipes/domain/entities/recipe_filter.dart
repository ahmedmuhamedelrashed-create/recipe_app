import 'package:equatable/equatable.dart';

import 'recipe.dart';

/// Search text plus ingredient chips. Pure Dart so it is trivial to test.
///
/// - [query] matches name, cuisine or any tag.
/// - [ingredients] is an AND filter: each term must appear in at least one of
///   the recipe's ingredient lines ("garlic" matches "Garlic, minced").
class RecipeFilter extends Equatable {
  const RecipeFilter({this.query = '', this.ingredients = const []});

  final String query;
  final List<String> ingredients;

  bool get isEmpty => query.trim().isEmpty && ingredients.isEmpty;

  RecipeFilter copyWith({String? query, List<String>? ingredients}) =>
      RecipeFilter(
        query: query ?? this.query,
        ingredients: ingredients ?? this.ingredients,
      );

  bool matches(Recipe recipe) {
    final q = query.trim().toLowerCase();
    if (q.isNotEmpty) {
      final haystack = [recipe.name, recipe.cuisine, ...recipe.tags]
          .map((s) => s.toLowerCase());
      if (!haystack.any((s) => s.contains(q))) return false;
    }
    final lines = recipe.ingredients.map((s) => s.toLowerCase()).toList();
    return ingredients.every(
      (term) => lines.any((line) => line.contains(term.toLowerCase())),
    );
  }

  @override
  List<Object?> get props => [query, ingredients];
}
