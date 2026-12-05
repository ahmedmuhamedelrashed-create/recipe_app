import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:recipe_app/core/error/failures.dart';
import 'package:recipe_app/features/recipes/data/datasources/recipe_local_data_source.dart';
import 'package:recipe_app/features/recipes/data/datasources/recipe_remote_data_source.dart';
import 'package:recipe_app/features/recipes/data/repositories/recipe_repository_impl.dart';
import 'package:recipe_app/features/recipes/domain/repositories/recipe_repository.dart';

import '../../support/fixtures.dart';

class _MockRemote extends Mock implements RecipeRemoteDataSource {}

class _MockLocal extends Mock implements RecipeLocalDataSource {}

void main() {
  late _MockRemote remote;
  late _MockLocal local;
  late DateTime now;
  late RecipeRepositoryImpl repo;

  final cached = [recipe(id: 1)];
  final downloaded = [recipe(id: 1), recipe(id: 2)];

  setUpAll(() {
    registerFallbackValue(recipe());
    registerFallbackValue(DateTime(2026));
  });

  setUp(() {
    remote = _MockRemote();
    local = _MockLocal();
    now = DateTime(2026, 12, 3, 12);
    repo = RecipeRepositoryImpl(remote, local, now: () => now, catalogTtl: const Duration(hours: 6));
    when(() => local.saveCatalog(any(), any())).thenAnswer((_) async {});
    when(() => local.save(any())).thenAnswer((_) async {});
  });

  void givenCache({required Duration age}) {
    when(() => local.readAll()).thenReturn(cached);
    when(() => local.catalogFetchedAt).thenReturn(now.subtract(age));
  }

  void givenNoCache() {
    when(() => local.readAll()).thenReturn([]);
    when(() => local.catalogFetchedAt).thenReturn(null);
  }

  group('getCatalog', () {
    test('fresh cache is returned without any request', () async {
      givenCache(age: const Duration(hours: 1));
      final catalog = await repo.getCatalog();
      expect(catalog.source, CatalogSource.freshCache);
      expect(catalog.recipes, cached);
      verifyNever(() => remote.fetchAll());
    });

    test('forceRefresh ignores a fresh cache', () async {
      givenCache(age: const Duration(hours: 1));
      when(() => remote.fetchAll()).thenAnswer((_) async => downloaded);
      final catalog = await repo.getCatalog(forceRefresh: true);
      expect(catalog.source, CatalogSource.network);
      verify(() => local.saveCatalog(downloaded, now)).called(1);
    });

    test('stale cache triggers a refresh and saves the result', () async {
      givenCache(age: const Duration(hours: 7));
      when(() => remote.fetchAll()).thenAnswer((_) async => downloaded);
      final catalog = await repo.getCatalog();
      expect(catalog.source, CatalogSource.network);
      expect(catalog.recipes, downloaded);
      expect(catalog.fetchedAt, now);
    });

    test('empty cache fetches from the network', () async {
      givenNoCache();
      when(() => remote.fetchAll()).thenAnswer((_) async => downloaded);
      expect((await repo.getCatalog()).source, CatalogSource.network);
    });

    test('stale cache is served when the refresh fails', () async {
      givenCache(age: const Duration(hours: 7));
      when(() => remote.fetchAll()).thenThrow(const NetworkFailure());
      final catalog = await repo.getCatalog();
      expect(catalog.source, CatalogSource.staleCache);
      expect(catalog.recipes, cached);
      expect(catalog.fetchedAt, now.subtract(const Duration(hours: 7)));
      verifyNever(() => local.saveCatalog(any(), any()));
    });

    test('failed forced refresh also falls back to a fresh cache', () async {
      givenCache(age: const Duration(minutes: 5));
      when(() => remote.fetchAll()).thenThrow(const RateLimitedFailure());
      expect((await repo.getCatalog(forceRefresh: true)).source, CatalogSource.staleCache);
    });

    test('failure with no cache is rethrown', () {
      givenNoCache();
      when(() => remote.fetchAll()).thenThrow(const NetworkFailure());
      expect(repo.getCatalog(), throwsA(isA<NetworkFailure>()));
    });
  });

  group('getRecipe', () {
    test('cached recipe is returned without a request, however old', () async {
      when(() => local.read(1)).thenReturn(recipe(id: 1));
      expect((await repo.getRecipe(1)).id, 1);
      verifyNever(() => remote.fetchById(any()));
    });

    test('cache miss fetches and stores the recipe', () async {
      when(() => local.read(2)).thenReturn(null);
      when(() => remote.fetchById(2)).thenAnswer((_) async => recipe(id: 2));
      expect((await repo.getRecipe(2)).id, 2);
      verify(() => local.save(any())).called(1);
    });

    test('cache miss with network failure throws', () {
      when(() => local.read(2)).thenReturn(null);
      when(() => remote.fetchById(2)).thenThrow(const NetworkFailure());
      expect(repo.getRecipe(2), throwsA(isA<NetworkFailure>()));
    });
  });
}
