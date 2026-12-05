import 'package:equatable/equatable.dart';

import '../entities/recipe.dart';

/// Where a [RecipeCatalog] came from. The UI only needs to react to
/// [staleCache] (show the "can't reach server" banner).
enum CatalogSource {
  /// Just downloaded.
  network,

  /// Served from cache, younger than the TTL. No request was made.
  freshCache,

  /// Served from cache older than the TTL because the refresh failed.
  staleCache,
}

class RecipeCatalog extends Equatable {
  const RecipeCatalog({
    required this.recipes,
    required this.fetchedAt,
    required this.source,
  });

  final List<Recipe> recipes;
  final DateTime fetchedAt;
  final CatalogSource source;

  @override
  List<Object?> get props => [recipes, fetchedAt, source];
}

abstract interface class RecipeRepository {
  /// Throws a `Failure` only when there is nothing cached to fall back on.
  Future<RecipeCatalog> getCatalog({bool forceRefresh = false});

  /// Cached copy if present, otherwise a network fetch. Throws a `Failure`.
  Future<Recipe> getRecipe(int id);
}
