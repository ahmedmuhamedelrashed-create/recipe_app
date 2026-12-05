import 'dart:convert';

import 'package:hive_ce/hive.dart';

import '../models/recipe_model.dart';

/// Hive-backed recipe cache. Values are JSON strings, so there are no
/// TypeAdapters or code generation to maintain.
class RecipeLocalDataSource {
  RecipeLocalDataSource(this._recipes, this._meta);

  static const _fetchedAtKey = 'catalogFetchedAt';

  final Box<String> _recipes;
  final Box<int> _meta;

  DateTime? get catalogFetchedAt {
    final ms = _meta.get(_fetchedAtKey);
    return ms == null ? null : DateTime.fromMillisecondsSinceEpoch(ms);
  }

  List<RecipeModel> readAll() {
    final result = <RecipeModel>[];
    for (final key in _recipes.keys.toList()) {
      final model = _decode(key as int);
      if (model != null) result.add(model);
    }
    result.sort((a, b) => a.id.compareTo(b.id));
    return result;
  }

  RecipeModel? read(int id) => _decode(id);

  /// Replaces the whole catalog, so recipes removed upstream disappear too.
  Future<void> saveCatalog(List<RecipeModel> recipes, DateTime fetchedAt) async {
    await _recipes.clear();
    await _recipes.putAll({
      for (final r in recipes) r.id: jsonEncode(r.toJson()),
    });
    await _meta.put(_fetchedAtKey, fetchedAt.millisecondsSinceEpoch);
  }

  /// Stores one recipe without touching the catalog timestamp.
  Future<void> save(RecipeModel recipe) =>
      _recipes.put(recipe.id, jsonEncode(recipe.toJson()));

  /// A corrupt entry is deleted and treated as a cache miss, never a crash.
  RecipeModel? _decode(int id) {
    final raw = _recipes.get(id);
    if (raw == null) return null;
    try {
      return RecipeModel.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      _recipes.delete(id);
      return null;
    }
  }
}
