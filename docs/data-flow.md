# Data flow per feature

## Browse recipes

```
RecipesPage (BlocProvider create: getIt<RecipeListCubit>()..load())
  -> RecipeListCubit.load()                      emits loading (only if nothing shown yet)
  -> RecipeRepository.getCatalog(forceRefresh)
       -> RecipeLocalDataSource.readAll + catalogFetchedAt     (decide fresh / stale / empty)
       -> RecipeRemoteDataSource.fetchAll()  [only if needed]  GET /recipes?limit=0 -> RecipeModel list
       -> RecipeLocalDataSource.saveCatalog(...)               [on success]
  <- RecipeCatalog(recipes, fetchedAt, source)
  -> emit success(catalog)  |  emit failure(Failure) when nothing cached
RecipeListState.visible = catalog.recipes.where(filter.matches)
RecipeCard list rebuilt by BlocBuilder
```

Pull-to-refresh and the retry buttons call `load(forceRefresh: true)`.

## Search and ingredient filter

```
SearchBar.onChanged   -> RecipeListCubit.setQuery(text)
Filter sheet "Add"    -> RecipeListCubit.addIngredient(term)      (trimmed, de-duplicated case-insensitively)
Chip delete           -> RecipeListCubit.removeIngredient(term)
Clear filters         -> RecipeListCubit.clearFilters()
```

Each call emits a new `RecipeListState` with a new `RecipeFilter`. No I/O. `RecipeFilter.matches`: query against name, cuisine, tags; every ingredient term must be contained in some ingredient line. The sheet is a separate route, so the page passes the same cubit in with `BlocProvider.value`.

Limitation: matching is substring on English text. "egg" also matches "eggplant", and Arabic terms will not match because recipe content is English.

## Recipe detail

```
tap card -> context.push('/recipe/:id')
RecipeDetailPage (create: getIt<RecipeDetailCubit>()..load(id, savedCopy: favourite?))
  -> RecipeRepository.getRecipe(id)
       local.read(id) hit  -> return
       miss                -> remote.fetchById(id) -> local.save -> return
  failure + savedCopy      -> show savedCopy
  failure, no savedCopy    -> error view
```

Preparation time is `Recipe.prepTimeMinutes`, shown on the card ("Prep: 20 min") and as the first info chip on the detail screen, next to cook time and total (`totalTimeMinutes`, derived).

## Favourites

```
FavouriteButton (list, detail, favourites) -> FavouritesCubit.toggle(recipe)
  -> FavouritesRepository.add / remove          Hive box `favourites`
  -> emit FavouritesState(getAll())             newest first
All FavouriteButtons and FavouritesPage listen to the same singleton cubit, so they update together.
App start: FavouritesCubit constructor reads the box synchronously (boxes are opened in configureDependencies).
```

## Settings

```
Language / theme segmented buttons -> SettingsCubit.setLanguage / setThemeMode
  -> emit new state (UI updates immediately) -> persist to Hive `settings`
app.dart BlocBuilder<SettingsCubit> -> MaterialApp.router(locale, themeMode)
Start-up: saved language, else device language if en/ar, else en; saved theme, else system.
```
