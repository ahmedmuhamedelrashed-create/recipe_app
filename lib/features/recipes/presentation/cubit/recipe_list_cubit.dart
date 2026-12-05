import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failures.dart';
import '../../domain/entities/recipe.dart';
import '../../domain/entities/recipe_filter.dart';
import '../../domain/repositories/recipe_repository.dart';

enum ListStatus { loading, success, failure }

class RecipeListState extends Equatable {
  const RecipeListState({
    this.status = ListStatus.loading,
    this.catalog,
    this.filter = const RecipeFilter(),
    this.failure,
  });

  final ListStatus status;
  final RecipeCatalog? catalog;
  final RecipeFilter filter;
  final Failure? failure;

  /// Derived, not stored: filtering is a cheap in-memory pass over ~50 items,
  /// and storing it would let it drift out of sync with [catalog] and [filter].
  List<Recipe> get visible =>
      (catalog?.recipes ?? const <Recipe>[]).where(filter.matches).toList();

  bool get isStale => catalog?.source == CatalogSource.staleCache;

  RecipeListState copyWith({
    ListStatus? status,
    RecipeCatalog? catalog,
    RecipeFilter? filter,
    Failure? failure,
  }) =>
      RecipeListState(
        status: status ?? this.status,
        catalog: catalog ?? this.catalog,
        filter: filter ?? this.filter,
        // A new status replaces the failure; a filter-only change keeps it.
        failure: status == null ? this.failure : failure,
      );

  @override
  List<Object?> get props => [status, catalog, filter, failure];
}

class RecipeListCubit extends Cubit<RecipeListState> {
  RecipeListCubit(this._repository) : super(const RecipeListState());

  final RecipeRepository _repository;

  /// [forceRefresh] is true for pull-to-refresh and the retry button. On a
  /// refresh we keep showing the current list; only the first load shows the
  /// full-screen spinner.
  Future<void> load({bool forceRefresh = false}) async {
    if (state.catalog == null) {
      emit(state.copyWith(status: ListStatus.loading));
    }
    try {
      final catalog = await _repository.getCatalog(forceRefresh: forceRefresh);
      emit(state.copyWith(status: ListStatus.success, catalog: catalog));
    } on Failure catch (failure) {
      emit(state.copyWith(status: ListStatus.failure, failure: failure));
    }
  }

  void setQuery(String query) =>
      emit(state.copyWith(filter: state.filter.copyWith(query: query)));

  void addIngredient(String ingredient) {
    final term = ingredient.trim();
    final exists = state.filter.ingredients
        .any((i) => i.toLowerCase() == term.toLowerCase());
    if (term.isEmpty || exists) return;
    emit(state.copyWith(
      filter: state.filter.copyWith(
        ingredients: [...state.filter.ingredients, term],
      ),
    ));
  }

  void removeIngredient(String ingredient) => emit(state.copyWith(
        filter: state.filter.copyWith(
          ingredients:
              state.filter.ingredients.where((i) => i != ingredient).toList(),
        ),
      ));

  void clearFilters() => emit(state.copyWith(filter: const RecipeFilter()));
}
