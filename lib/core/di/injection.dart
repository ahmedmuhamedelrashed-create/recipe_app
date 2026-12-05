import 'dart:ui';

import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

import '../../features/favourites/data/favourites_repository_impl.dart';
import '../../features/favourites/domain/favourites_repository.dart';
import '../../features/favourites/presentation/cubit/favourites_cubit.dart';
import '../../features/recipes/data/datasources/recipe_local_data_source.dart';
import '../../features/recipes/data/datasources/recipe_remote_data_source.dart';
import '../../features/recipes/data/repositories/recipe_repository_impl.dart';
import '../../features/recipes/domain/repositories/recipe_repository.dart';
import '../../features/recipes/presentation/cubit/recipe_detail_cubit.dart';
import '../../features/recipes/presentation/cubit/recipe_list_cubit.dart';
import '../../features/settings/data/settings_local_data_source.dart';
import '../../features/settings/presentation/cubit/settings_cubit.dart';
import '../network/dio_client.dart';
import '../router/app_router.dart';
import '../storage/hive_boxes.dart';

final getIt = GetIt.instance;

/// Call once, before `runApp`. Rule of thumb used here:
/// data sources, repositories and app-wide cubits are singletons;
/// screen-scoped cubits are factories (a fresh one per screen).
Future<void> configureDependencies() async {
  final boxes = await openHiveBoxes();

  getIt
    ..registerSingleton<Dio>(createDio())
    ..registerSingleton<RecipeRemoteDataSource>(RecipeRemoteDataSource(getIt()))
    ..registerSingleton<RecipeLocalDataSource>(
      RecipeLocalDataSource(boxes.recipes, boxes.recipeMeta),
    )
    ..registerSingleton<RecipeRepository>(
      RecipeRepositoryImpl(getIt(), getIt()),
    )
    ..registerSingleton<FavouritesRepository>(
      FavouritesRepositoryImpl(boxes.favourites),
    )
    ..registerSingleton<SettingsLocalDataSource>(
      SettingsLocalDataSource(boxes.settings),
    )
    ..registerSingleton<FavouritesCubit>(FavouritesCubit(getIt()))
    ..registerSingleton<SettingsCubit>(
      SettingsCubit(
        getIt(),
        deviceLocale: PlatformDispatcher.instance.locale,
      ),
    )
    ..registerSingleton<GoRouter>(createRouter())
    ..registerFactory<RecipeListCubit>(() => RecipeListCubit(getIt()))
    ..registerFactory<RecipeDetailCubit>(() => RecipeDetailCubit(getIt()));
}
