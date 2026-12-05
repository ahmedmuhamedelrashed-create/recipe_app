import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:recipe_app/features/favourites/data/favourites_repository_impl.dart';
import 'package:recipe_app/features/favourites/presentation/cubit/favourites_cubit.dart';

import '../../support/fixtures.dart';

void main() {
  late Directory dir;
  late Box<String> box;
  var clock = DateTime(2026, 12, 3, 10);

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('fav_test');
    Hive.init(dir.path);
    box = await Hive.openBox<String>('favourites');
  });

  tearDown(() async {
    await Hive.close();
    await dir.delete(recursive: true);
  });

  FavouritesRepositoryImpl newRepo() => FavouritesRepositoryImpl(
        box,
        now: () => clock = clock.add(const Duration(minutes: 1)),
      );

  test('toggle adds, then removes; newest first', () async {
    final cubit = FavouritesCubit(newRepo());
    await cubit.toggle(recipe(id: 1));
    await cubit.toggle(recipe(id: 2));
    expect(cubit.state.recipes.map((r) => r.id), [2, 1]);
    expect(cubit.state.isFavourite(1), isTrue);

    await cubit.toggle(recipe(id: 1));
    expect(cubit.state.recipes.map((r) => r.id), [2]);
    expect(cubit.state.isFavourite(1), isFalse);
  });

  test('favourites persist: a new cubit over the same box sees them', () async {
    await FavouritesCubit(newRepo()).toggle(recipe(id: 3));
    final reloaded = FavouritesCubit(newRepo());
    expect(reloaded.state.byId(3)?.name, 'Classic Margherita Pizza');
  });

  test('corrupt entry is dropped instead of crashing', () async {
    await box.put(8, 'garbage');
    expect(newRepo().getAll(), isEmpty);
    expect(box.containsKey(8), isFalse);
  });
}
