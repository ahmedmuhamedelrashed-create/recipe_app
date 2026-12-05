# Architecture

Feature-first clean architecture, kept as small as the app allows.

```
presentation  ->  domain  <-  data
(cubits, pages)   (entities,   (models, data sources,
                   repository   repository impl)
                   interfaces)
```

Dependencies point inward: presentation and data both depend on domain; domain depends on nothing but Dart and Equatable.

## Layers in `features/recipes`

| Layer | Files | Job |
|---|---|---|
| domain | `entities/recipe.dart`, `entities/recipe_filter.dart`, `repositories/recipe_repository.dart` | The vocabulary. `RecipeFilter.matches` is the search/ingredient rule, pure Dart. `RecipeRepository` is the interface cubits use, and also defines `RecipeCatalog` / `CatalogSource`. |
| data | `models/recipe_model.dart`, `datasources/recipe_remote_data_source.dart`, `datasources/recipe_local_data_source.dart`, `repositories/recipe_repository_impl.dart` | JSON mapping, Dio calls, Hive reads/writes, and the cache policy. |
| presentation | `cubit/recipe_list_cubit.dart`, `cubit/recipe_detail_cubit.dart`, `pages/`, `widgets/` | UI state and widgets. |

## Decisions you may want to question

- **No use-case classes.** Each cubit calls one or two repository methods. A use case that only forwards a call adds a file and no behaviour. Add one when logic is shared by two cubits.
- **No `Either`/`Result` type.** The data layer throws `Failure` (a sealed class in `core/error/failures.dart`); cubits catch `Failure` only. Exhaustive `switch` over the sealed class (see `core/error/failure_message.dart`) gives the compiler-checked mapping that `Either` would.
- **`RecipeModel extends Recipe`.** Saves a mapper class. The model only adds JSON.
- **Favourites is its own feature** with its own box. It stores a full copy of the recipe, so it does not depend on the recipe cache (see docs/caching.md).
- **Filtering is derived state.** `RecipeListState.visible` is a getter over `catalog` and `filter`, so it cannot get out of sync.

## State management

Cubits only. App-wide: `SettingsCubit`, `FavouritesCubit` (singletons, provided at the root in `app.dart` with `BlocProvider.value`). Screen-scoped: `RecipeListCubit`, `RecipeDetailCubit` (created by the page's `BlocProvider`, closed with it).

Because the Recipes tab lives in a `StatefulShellRoute.indexedStack`, its page and cubit stay alive when you switch tabs, so the search text and filters survive tab switches.

## Dependency injection

`core/di/injection.dart`, one function, `configureDependencies()`, called in `main()` before `runApp`. Singletons for Dio, data sources, repositories, app-wide cubits and the router; factories for screen cubits. Tests do not use get_it: they construct classes directly with fakes or mocks.

## Routing

`core/router/app_router.dart`. A `StatefulShellRoute.indexedStack` holds the three tabs (`/recipes`, `/favourites`, `/settings`). `/recipe/:id` sits outside the shell on the root navigator, so it covers the bottom bar, and is pushed from both the list and favourites. A non-numeric id redirects to `/recipes`.

## Localization and theming

`lib/l10n/*.arb` with `flutter gen-l10n`. `SettingsCubit` owns the `Locale` and `ThemeMode` and persists them in the `settings` box; `MaterialApp.router` reads them, and Flutter flips directionality for `ar` by itself. Layout code uses directional APIs (`EdgeInsetsDirectional`, `AlignmentDirectional`) where it matters.

`lib/l10n/localization_delegates.dart` exists because the generated delegate list references the deprecated Material delegate; see the comment in that file.
