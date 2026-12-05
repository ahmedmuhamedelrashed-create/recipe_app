import '../../recipes/domain/entities/recipe.dart';

abstract interface class FavouritesRepository {
  /// Most recently added first.
  List<Recipe> getAll();
  Future<void> add(Recipe recipe);
  Future<void> remove(int id);
}
