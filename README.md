# Recipe App (practice app 3 of 8)

Recipes from a public API, search, ingredient filter, favourites saved on the device, and a detail screen with prep time. The point of the exercise is **API integration and caching**: read `docs/` after you have run it.

Stack: Flutter, Dart, flutter_bloc (Cubit), get_it, go_router, Dio, Hive (hive_ce), Material 3, Arabic + English with an in-app switch, light and dark themes.

## API

**DummyJSON Recipes**: https://dummyjson.com/docs/recipes

| | |
|---|---|
| Key / account | None. No sign-up, no paid tier needed. |
| Mobile use | Plain HTTPS JSON, no CORS or origin restrictions that matter for a mobile client. |
| Endpoints used | `GET /recipes?limit=0` (whole catalog, 50 recipes), `GET /recipes/{id}` |
| Prep time | `prepTimeMinutes` and `cookTimeMinutes` are fields on every recipe. |
| Rate limit | Not documented. The responses carry `x-ratelimit-limit: 100` with a `x-ratelimit-reset` timestamp that moved by about 10 seconds between calls when I probed it on 3 Dec 2026, i.e. roughly 100 requests per short window per IP. The app makes one request per 6 hours in normal use, so it stays far below that. A 429 is mapped to `RateLimitedFailure` ("Too many requests"). Treat these numbers as observed, not guaranteed. |
| Language | Recipe text is English only. The UI is translated; recipe content is not. |

Why not TheMealDB: its free test key has no preparation time field, and its multi-ingredient filter is paid. See `docs/api-layer.md`.

### Configuration

Nothing to configure. The base URL is one constant in `lib/core/network/dio_client.dart` (`recipesApiBaseUrl`). To point at a mock server, change that value.

## Run

Requires a recent stable Flutter (developed and tested on Flutter 3.50.1 / Dart 3.14).

```bash
flutter pub get
flutter run                 # pick an emulator or device
flutter test                # 45 tests
flutter analyze
```

The generated localization files are committed in `lib/l10n/`. To regenerate after editing the `.arb` files: `flutter gen-l10n`.

Note: this Flutter version moved Material into the `material_ui` package, which is what `flutter create` generates, so the code imports `package:material_ui/material_ui.dart`. On an older Flutter, replace that import with `package:flutter/material.dart` and drop the `material_ui` dependency (see `lib/l10n/localization_delegates.dart` too: use `GlobalMaterialLocalizations.delegates` from `flutter_localizations`).

## Try these

- Search `chicken`; open the filter icon and add `garlic` and `rice`: recipes must contain all listed ingredients.
- Turn on airplane mode, kill the app, reopen it: recipes load from the cache. If the cache is older than 6 hours you get the "showing recipes saved on ..." banner.
- Heart a recipe, go offline, open it from Favourites.
- Settings: switch to Arabic (layout flips to RTL) and to dark mode; both persist across restarts.

## Layout

```
lib/
  main.dart, app.dart
  core/            di, network (Dio), error (Failure types), router, theme, storage (Hive boxes), shared widgets
  features/
    recipes/       data (models, remote + local data sources, repository impl)
                   domain (Recipe, RecipeFilter, RecipeRepository)
                   presentation (cubits, pages, widgets)
    favourites/    data, domain, presentation
    settings/      data, presentation (language and theme)
  l10n/            app_en.arb, app_ar.arb (+ generated files)
test/              mirrors lib/; fixtures in test/support
docs/              architecture, api-layer, caching, errors-and-empty-states, data-flow
```

Docs: [architecture](docs/architecture.md), [API layer](docs/api-layer.md), [caching and staleness](docs/caching.md), [error and empty states](docs/errors-and-empty-states.md), [data flow per feature](docs/data-flow.md).

## What was and was not verified

`flutter analyze`: no issues. `flutter test`: 45 tests pass (models, filter, Dio error mapping, Hive cache, cache policy, cubits, favourites persistence, settings, and widget tests including Arabic/RTL). The Dart code also compiles: a `flutter build web` of a copy of this project succeeded. Not verified: running on a device or emulator (no screenshots or visual check), and Android/iOS builds (no Android SDK or Xcode where this was built). The live API response shape was checked with curl on 3 Dec 2026, but the app was not run against it.
