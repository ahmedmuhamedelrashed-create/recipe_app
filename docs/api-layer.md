# API layer

## Choice of API

DummyJSON Recipes (`https://dummyjson.com/recipes`). Criteria: no key, plain HTTPS, has preparation time, returns structured ingredients. TheMealDB, the usual alternative, was rejected: the free test key's data has no prep time, and filtering by several ingredients needs a paid key.

Trade-off: DummyJSON is a mock-data service, not a production recipe source. The code does not care; swapping the API means changing `RecipeModel.fromJson` and the two calls in the remote data source.

## Endpoints

| Call | Used for |
|---|---|
| `GET /recipes?limit=0` | The whole catalog in one response (50 recipes, about 45 KB). |
| `GET /recipes/{id}` | One recipe, only on a cache miss in the detail screen. |

DummyJSON also has `GET /recipes/search?q=` and `GET /recipes?limit&skip` for paging. They are deliberately unused: with 50 recipes, downloading everything once and filtering in memory is faster, works offline, and uses one request instead of one per keystroke. If the catalog were thousands of items you would switch to paged and server-side search, and the cache would become per-page.

## Dio setup (`core/network/dio_client.dart`)

One `Dio` instance, base URL, 10 s connect timeout, 15 s receive timeout, `Accept: application/json`. No interceptors: there is no auth, and logging/retry would hide the behaviour this app is meant to teach. Add `LogInterceptor` while debugging if you like.

## Error mapping (`recipe_remote_data_source.dart`)

`_guard` is the only place `DioException` is handled:

| Dio outcome | Failure |
|---|---|
| connection timeout, send/receive timeout, connection error, anything else non-HTTP | `NetworkFailure` |
| 404 | `NotFoundFailure` |
| 429 | `RateLimitedFailure` |
| other status | `ServerFailure(statusCode)` |
| 200 but body not the expected shape (`recipes` not a list, wrong field types) | `UnexpectedFailure` |

Nothing above the data layer imports Dio.

## Parsing (`recipe_model.dart`)

`fromJson` is tolerant of missing optional numbers and strings (defaults to `0`/empty) and strict about the required ones (`id`, `name`). A `TypeError` from a bad cast is converted to `UnexpectedFailure`, so a malformed response becomes a normal, handled error instead of a crash.

`toJson` writes the API's own key names (`image`, `mealType`, ...) so the same `fromJson` reads the Hive cache.

## Rate limits

See README. In practice: one catalog request per 6 hours, plus one per pull-to-refresh/retry, plus a detail request only for a recipe not in the cache (which in normal use never happens, since the catalog contains full recipe data). Pull-to-refresh is the only user action that can spam the API; if you want a guard, add a minimum interval in `RecipeRepositoryImpl.getCatalog` for `forceRefresh`.

## Testing

`test/features/recipes/recipe_remote_data_source_test.dart` replaces Dio's `HttpClientAdapter` with a fake, so the real Dio pipeline and the error mapping are exercised without a network.
