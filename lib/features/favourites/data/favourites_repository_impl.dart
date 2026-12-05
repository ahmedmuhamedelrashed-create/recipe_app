import 'dart:convert';

import 'package:hive_ce/hive.dart';

import '../../recipes/data/models/recipe_model.dart';
import '../../recipes/domain/entities/recipe.dart';
import '../domain/favourites_repository.dart';

/// Stores the full recipe, not just its id, so favourites open offline and
/// survive a catalog refresh that drops the recipe upstream.
class FavouritesRepositoryImpl implements FavouritesRepository {
  FavouritesRepositoryImpl(this._box, {DateTime Function()? now})
      : _now = now ?? DateTime.now;

  final Box<String> _box;
  final DateTime Function() _now;

  @override
  List<Recipe> getAll() {
    final entries = <({int addedAt, Recipe recipe})>[];
    for (final key in _box.keys.toList()) {
      try {
        final map = jsonDecode(_box.get(key)!) as Map<String, dynamic>;
        entries.add((
          addedAt: map['addedAt'] as int,
          recipe: RecipeModel.fromJson(map['recipe'] as Map<String, dynamic>),
        ));
      } catch (_) {
        _box.delete(key); // corrupt entry: drop it instead of crashing
      }
    }
    entries.sort((a, b) => b.addedAt.compareTo(a.addedAt));
    return [for (final e in entries) e.recipe];
  }

  @override
  Future<void> add(Recipe recipe) => _box.put(
        recipe.id,
        jsonEncode({
          'addedAt': _now().millisecondsSinceEpoch,
          'recipe': RecipeModel.fromEntity(recipe).toJson(),
        }),
      );

  @override
  Future<void> remove(int id) => _box.delete(id);
}
