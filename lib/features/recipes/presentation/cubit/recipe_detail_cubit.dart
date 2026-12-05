import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failures.dart';
import '../../domain/entities/recipe.dart';
import '../../domain/repositories/recipe_repository.dart';

class RecipeDetailState extends Equatable {
  const RecipeDetailState({this.recipe, this.failure});

  final Recipe? recipe;
  final Failure? failure;

  bool get isLoading => recipe == null && failure == null;

  @override
  List<Object?> get props => [recipe, failure];
}

class RecipeDetailCubit extends Cubit<RecipeDetailState> {
  RecipeDetailCubit(this._repository) : super(const RecipeDetailState());

  final RecipeRepository _repository;

  /// [savedCopy] is the favourite with this id, if any. It is the last
  /// fallback when the cache misses and the network is down.
  Future<void> load(int id, {Recipe? savedCopy}) async {
    emit(const RecipeDetailState());
    try {
      emit(RecipeDetailState(recipe: await _repository.getRecipe(id)));
    } on Failure catch (failure) {
      emit(savedCopy != null
          ? RecipeDetailState(recipe: savedCopy)
          : RecipeDetailState(failure: failure));
    }
  }
}
