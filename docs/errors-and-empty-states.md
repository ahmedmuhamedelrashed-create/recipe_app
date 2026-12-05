# Error and empty states

## Failure types

`core/error/failures.dart`: `NetworkFailure`, `RateLimitedFailure`, `NotFoundFailure`, `ServerFailure(statusCode)`, `UnexpectedFailure`. Turned into localized text by `core/error/failure_message.dart`.

## Recipes tab (`recipes_page.dart`)

| Situation | What the user sees |
|---|---|
| First load, no cache | Full-screen spinner |
| First load fails, no cache | `MessageView` with the failure text and a **Try again** button (forces a refresh) |
| Cache older than the TTL, refresh fails | The list from cache plus a banner: "Can't reach the server. Showing recipes saved on <date>." with a retry button |
| Pull-to-refresh fails with fresh cache | Same banner (the repository returns `staleCache`) |
| Pull-to-refresh succeeds | List updates in place, banner disappears; no spinner replaces the list |
| Search/ingredients match nothing | "No recipes match" with a **Clear filters** button, inside a scrollable list so pull-to-refresh still works |

## Detail screen (`recipe_detail_page.dart`)

| Situation | What the user sees |
|---|---|
| Loading | Spinner |
| Cached, or fetched | The recipe |
| Not cached, offline, and the recipe is a favourite | The saved copy |
| Not cached, offline, not a favourite | Error view with retry. If the failure is `NotFoundFailure` the retry button is hidden (retrying cannot help). |

## Favourites tab

Empty: "No favourites yet" with a hint. Never shows an error: it only reads local storage.

## Settings

No failure path. A failed Hive write would throw in the cubit; the setting still applies for the session because the state is emitted first.

## What a failure does not do

A refresh failure never discards data already on screen, and an `Exception` that is not a `Failure` is not caught anywhere, so real bugs surface instead of becoming "Something went wrong".
