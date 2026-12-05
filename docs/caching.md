# Caching strategy and staleness rules

Two caches, one rule: **show something if we have it, say so if it is old, fail only when there is nothing.**

## What is cached, where

| Data | Store | Key | Notes |
|---|---|---|---|
| Recipe catalog and any recipe fetched by id | Hive box `recipes` (`Box<String>`) | recipe id | Value is the recipe as a JSON string. No TypeAdapters, no codegen. |
| Catalog timestamp | Hive box `recipe_meta` (`Box<int>`) | `catalogFetchedAt` | Epoch ms of the last *successful* full download. |
| Favourites | Hive box `favourites` | recipe id | `{"addedAt": ms, "recipe": {...}}`. Full copy, not an id. |
| Language, theme | Hive box `settings` | `locale`, `themeMode` | |
| Images | `cached_network_image` disk cache | URL | Managed by the package, separate from Hive. |

Code: `RecipeLocalDataSource` (storage), `RecipeRepositoryImpl` (policy). Storage knows nothing about time-to-live; policy knows nothing about Hive. That split is what makes the policy testable with mocks.

## Catalog: `RecipeRepositoryImpl.getCatalog`

TTL = **6 hours** (`catalogTtl`, constructor parameter).

```
cache present AND age < TTL AND not forceRefresh   -> return cache            (CatalogSource.freshCache, no request)
otherwise try network:
   success                                          -> replace cache, stamp now (CatalogSource.network)
   Failure and cache present (any age)              -> return cache            (CatalogSource.staleCache)
   Failure and no cache                             -> rethrow the Failure
```

Why 6 hours: recipes are effectively static content, so freshness barely matters, while each refresh costs a request and battery. Tune it in one place.

"Stale" means exactly one thing in the UI: the last refresh attempt failed and the data is older than the TTL, or a forced refresh failed. The list shows a banner with the date the data was saved and a retry button. Fresh cache hits are silent.

Whole-catalog replacement: `saveCatalog` clears the box and writes the new list, so recipes the API dropped disappear. It also means a half-finished write (app killed between `clear` and `putAll`) leaves an empty or partial box with an old timestamp; the next launch sees fewer recipes and, if the box is empty, refetches. That is acceptable for a cache; for something you could not refetch you would write to a temporary box and swap.

## Single recipe: `getRecipe`

Cache first, **no TTL**. Any cached copy is returned, however old. Reasoning: the catalog response already contains the full recipe, so the detail screen virtually always hits the cache, and recipe text does not change. Only a miss (for example a deep link to an id that is not in the catalog) goes to the network, and the result is stored.

Consequence to be aware of: if the API edits a recipe, a favourite or detail view shows the old text until the next catalog refresh overwrites that id.

## Favourites are independent of the recipe cache

A favourite is stored as a complete copy. Reasons: it must work offline forever, and `saveCatalog` wipes the recipe box, so storing only ids would break a favourite whose recipe vanished from the API. Detail screen fallback order for a favourite: recipe cache, network, then the favourite's own copy (`RecipeDetailCubit.load(savedCopy:)`).

A favourite is a snapshot: it does not update when the catalog refreshes. Acceptable here; the alternative is to merge on refresh.

## Corrupt data

Both `RecipeLocalDataSource` and `FavouritesRepositoryImpl` catch decode errors per entry, delete the bad entry, and treat it as missing. A schema change to the cached JSON therefore degrades to a refetch, not a crash. For a breaking change in what you store, change the box name.

## Not done on purpose

- No background refresh, no ETag/If-Modified-Since (DummyJSON is a mock service and this keeps the policy readable).
- No connectivity_plus: we do not pre-check connectivity, we try the request and handle the failure. A connectivity check can be wrong and does not remove the need for error handling.
- No cache of search results: filtering is local.

## Tests

`recipe_repository_impl_test.dart` covers every branch above with an injected clock (`now:`) and mocked data sources. `recipe_local_data_source_test.dart` and `favourites_test.dart` run against a real Hive box in a temp directory.
