import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../recipes/domain/entities/recipe.dart';
import '../../domain/favourites_repository.dart';

class FavouritesState extends Equatable {
  const FavouritesState(this.recipes);

  final List<Recipe> recipes;

  bool isFavourite(int id) => recipes.any((r) => r.id == id);
  Recipe? byId(int id) => recipes.where((r) => r.id == id).firstOrNull;

  @override
  List<Object?> get props => [recipes];
}

/// App-wide singleton: the heart icon on the list, detail and favourites
/// screens all read the same state.
class FavouritesCubit extends Cubit<FavouritesState> {
  FavouritesCubit(this._repository)
      : super(FavouritesState(_repository.getAll()));

  final FavouritesRepository _repository;

  Future<void> toggle(Recipe recipe) async {
    if (state.isFavourite(recipe.id)) {
      await _repository.remove(recipe.id);
    } else {
      await _repository.add(recipe);
    }
    emit(FavouritesState(_repository.getAll()));
  }
}
