import '../../../../core/error/failures.dart';
import '../../domain/entities/recipe.dart';
import '../../domain/repositories/recipe_repository.dart';
import '../datasources/recipe_local_data_source.dart';
import '../datasources/recipe_remote_data_source.dart';

class RecipeRepositoryImpl implements RecipeRepository {
  RecipeRepositoryImpl(
    this._remote,
    this._local, {
    DateTime Function()? now,
    this.catalogTtl = const Duration(hours: 6),
  }) : _now = now ?? DateTime.now;

  final RecipeRemoteDataSource _remote;
  final RecipeLocalDataSource _local;
  final DateTime Function() _now;
  final Duration catalogTtl;

  @override
  Future<RecipeCatalog> getCatalog({bool forceRefresh = false}) async {
    final cached = _local.readAll();
    final cachedAt = _local.catalogFetchedAt;
    final hasCache = cached.isNotEmpty && cachedAt != null;

    final isFresh = hasCache && _now().difference(cachedAt) < catalogTtl;
    if (isFresh && !forceRefresh) {
      return RecipeCatalog(
        recipes: cached,
        fetchedAt: cachedAt,
        source: CatalogSource.freshCache,
      );
    }

    try {
      final remote = await _remote.fetchAll();
      final now = _now();
      await _local.saveCatalog(remote, now);
      return RecipeCatalog(
        recipes: remote,
        fetchedAt: now,
        source: CatalogSource.network,
      );
    } on Failure {
      // Stale data beats an error screen. Only fail when there is no data.
      if (hasCache) {
        return RecipeCatalog(
          recipes: cached,
          fetchedAt: cachedAt,
          source: CatalogSource.staleCache,
        );
      }
      rethrow;
    }
  }

  @override
  Future<Recipe> getRecipe(int id) async {
    // Recipe content rarely changes, so any cached copy is good enough for the
    // detail screen, however old. Only a miss goes to the network.
    final cached = _local.read(id);
    if (cached != null) return cached;

    final remote = await _remote.fetchById(id);
    await _local.save(remote);
    return remote;
  }
}
