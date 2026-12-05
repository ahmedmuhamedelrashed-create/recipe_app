import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:recipe_app/core/error/failures.dart';
import 'package:recipe_app/features/recipes/domain/repositories/recipe_repository.dart';
import 'package:recipe_app/features/recipes/presentation/cubit/recipe_detail_cubit.dart';
import 'package:recipe_app/features/recipes/presentation/cubit/recipe_list_cubit.dart';

import '../../support/fixtures.dart';

class _MockRepo extends Mock implements RecipeRepository {}

void main() {
  late _MockRepo repo;
  final catalog = RecipeCatalog(
    recipes: [
      recipe(id: 1),
      recipe(id: 2, name: 'Vegetarian Stir-Fry', ingredients: ['Tofu', 'Garlic, minced']),
    ],
    fetchedAt: DateTime(2026, 12, 3),
    source: CatalogSource.network,
  );

  setUp(() => repo = _MockRepo());

  group('RecipeListCubit', () {
    blocTest<RecipeListCubit, RecipeListState>(
      'load: loading then success',
      build: () {
        when(() => repo.getCatalog(forceRefresh: false)).thenAnswer((_) async => catalog);
        return RecipeListCubit(repo);
      },
      act: (c) => c.load(),
      expect: () => [
        const RecipeListState(status: ListStatus.loading),
        RecipeListState(status: ListStatus.success, catalog: catalog),
      ],
    );

    blocTest<RecipeListCubit, RecipeListState>(
      'load failure with no data: loading then failure',
      build: () {
        when(() => repo.getCatalog(forceRefresh: false)).thenThrow(const NetworkFailure());
        return RecipeListCubit(repo);
      },
      act: (c) => c.load(),
      expect: () => [
        const RecipeListState(status: ListStatus.loading),
        isA<RecipeListState>()
            .having((s) => s.status, 'status', ListStatus.failure)
            .having((s) => s.failure, 'failure', isA<NetworkFailure>()),
      ],
    );

    blocTest<RecipeListCubit, RecipeListState>(
      'refresh keeps the list on screen (no loading state)',
      build: () {
        when(() => repo.getCatalog(forceRefresh: true)).thenAnswer((_) async => catalog);
        return RecipeListCubit(repo);
      },
      seed: () => RecipeListState(status: ListStatus.success, catalog: catalog),
      act: (c) => c.load(forceRefresh: true),
      expect: () => <RecipeListState>[],
    );

    test('query and ingredients narrow `visible`; clearFilters restores it', () async {
      when(() => repo.getCatalog(forceRefresh: false)).thenAnswer((_) async => catalog);
      final cubit = RecipeListCubit(repo);
      await cubit.load();
      expect(cubit.state.visible, hasLength(2));

      cubit.setQuery('stir');
      expect(cubit.state.visible.map((r) => r.id), [2]);

      cubit.setQuery('');
      cubit.addIngredient(' garlic ');
      cubit.addIngredient('Garlic'); // duplicate ignored
      cubit.addIngredient('   '); // blank ignored
      expect(cubit.state.filter.ingredients, ['garlic']);
      expect(cubit.state.visible.map((r) => r.id), [2]);

      cubit.removeIngredient('garlic');
      expect(cubit.state.visible, hasLength(2));

      cubit.setQuery('zzz');
      cubit.clearFilters();
      expect(cubit.state.filter.isEmpty, isTrue);
      await cubit.close();
    });
  });

  group('RecipeDetailCubit', () {
    blocTest<RecipeDetailCubit, RecipeDetailState>(
      'success',
      build: () {
        when(() => repo.getRecipe(1)).thenAnswer((_) async => recipe(id: 1));
        return RecipeDetailCubit(repo);
      },
      act: (c) => c.load(1),
      expect: () => [const RecipeDetailState(), RecipeDetailState(recipe: recipe(id: 1))],
    );

    blocTest<RecipeDetailCubit, RecipeDetailState>(
      'failure without a saved copy',
      build: () {
        when(() => repo.getRecipe(1)).thenThrow(const NetworkFailure());
        return RecipeDetailCubit(repo);
      },
      act: (c) => c.load(1),
      expect: () => [const RecipeDetailState(), const RecipeDetailState(failure: NetworkFailure())],
    );

    blocTest<RecipeDetailCubit, RecipeDetailState>(
      'failure falls back to the favourite copy',
      build: () {
        when(() => repo.getRecipe(1)).thenThrow(const NetworkFailure());
        return RecipeDetailCubit(repo);
      },
      act: (c) => c.load(1, savedCopy: recipe(id: 1)),
      expect: () => [const RecipeDetailState(), RecipeDetailState(recipe: recipe(id: 1))],
    );
  });
}
