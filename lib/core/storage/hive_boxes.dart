import 'package:hive_ce_flutter/hive_ce_flutter.dart';

abstract final class HiveBoxes {
  /// key: recipe id (int) -> value: recipe JSON string
  static const recipes = 'recipes';

  /// key: 'catalogFetchedAt' -> value: epoch milliseconds
  static const recipeMeta = 'recipe_meta';

  /// key: recipe id (int) -> value: {"addedAt": ms, "recipe": {...}} as JSON string
  static const favourites = 'favourites';

  /// key: 'locale' | 'themeMode' -> value: string
  static const settings = 'settings';
}

/// Opens every box up front so the rest of the app can read synchronously.
Future<HiveBoxesBundle> openHiveBoxes() async {
  await Hive.initFlutter();
  return HiveBoxesBundle(
    recipes: await Hive.openBox<String>(HiveBoxes.recipes),
    recipeMeta: await Hive.openBox<int>(HiveBoxes.recipeMeta),
    favourites: await Hive.openBox<String>(HiveBoxes.favourites),
    settings: await Hive.openBox<String>(HiveBoxes.settings),
  );
}

class HiveBoxesBundle {
  const HiveBoxesBundle({
    required this.recipes,
    required this.recipeMeta,
    required this.favourites,
    required this.settings,
  });

  final Box<String> recipes;
  final Box<int> recipeMeta;
  final Box<String> favourites;
  final Box<String> settings;
}
