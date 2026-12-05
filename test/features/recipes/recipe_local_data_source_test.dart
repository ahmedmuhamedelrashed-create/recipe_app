import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:recipe_app/features/recipes/data/datasources/recipe_local_data_source.dart';

import '../../support/fixtures.dart';

void main() {
  late Directory dir;
  late Box<String> recipes;
  late Box<int> meta;
  late RecipeLocalDataSource local;

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('hive_test');
    Hive.init(dir.path);
    recipes = await Hive.openBox<String>('recipes');
    meta = await Hive.openBox<int>('meta');
    local = RecipeLocalDataSource(recipes, meta);
  });

  tearDown(() async {
    await Hive.close();
    await dir.delete(recursive: true);
  });

  test('empty cache has no timestamp and no recipes', () {
    expect(local.readAll(), isEmpty);
    expect(local.catalogFetchedAt, isNull);
  });

  test('saveCatalog stores recipes and timestamp, replacing old ones', () async {
    final at = DateTime(2026, 12, 3, 10);
    await local.saveCatalog([recipe(id: 1), recipe(id: 2)], at);
    await local.saveCatalog([recipe(id: 2), recipe(id: 3)], at);
    expect(local.readAll().map((r) => r.id), [2, 3]);
    expect(local.catalogFetchedAt, at);
  });

  test('corrupt entry is dropped and treated as a miss', () async {
    await recipes.put(5, '{not json');
    expect(local.read(5), isNull);
    expect(recipes.containsKey(5), isFalse);
  });

  test('save adds one recipe without touching the timestamp', () async {
    await local.save(recipe(id: 9));
    expect(local.read(9)?.id, 9);
    expect(local.catalogFetchedAt, isNull);
  });
}
