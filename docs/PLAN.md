# Implementation plan (15 parts, one commit each)

App: Anime Watchlist, Flutter (Dart), Jikan v4 API. Demo on 14.12.
Each part is one commit with the exact message shown. Parts are implemented one at a time, in order.

## Rules

- One part, one commit. Use the commit message given in the part. Never squash, amend old commits, or rewrite history.
- Implement only the part you were asked to do. Do not start the next part.
- Screen files in `lib/ui/` never import `dio`, `retrofit`, or `drift`. Check: `grep -rE "package:(dio|retrofit|drift)" lib/ui` must print nothing.
- No secrets. Jikan needs no key.
- Folders: `lib/ui/` (theme, navigation, common, discover, detail, list, entry, settings), `lib/data/` (remote, local, repository, model), `lib/di/`, `lib/work/`.
- Colors come from `Theme.of(context).colorScheme`, never hardcoded (the seed color in `app_theme.dart` is the only literal).

### Verifying each part

Parts are implemented locally with the Flutter SDK available, so every part must pass before it is committed:

- `flutter analyze` reports no issues and `flutter test` passes.
- Generated files (`*.g.dart`) are produced with `dart run build_runner build --delete-conflicting-outputs` and committed with the part that needs them.
- The `android/` folder is in the repository; make the manifest and Gradle edits a part needs directly.
- Start from the pinned versions below; if one does not resolve with the current SDK, use the nearest compatible version and note it in the commit.
- Keep code simple. Prefer plain, well-known APIs over clever ones.

### Pinned versions

```yaml
dependencies:
  flutter_riverpod: ^2.6.1
  shared_preferences: ^2.3.0
  go_router: ^14.6.0
  dio: ^5.7.0
  retrofit: ^4.4.1
  json_annotation: ^4.9.0
  drift: ^2.21.0
  drift_flutter: ^0.2.1
  cached_network_image: ^3.4.1
  workmanager: ^0.5.2
  flutter_local_notifications: ^18.0.1
dev_dependencies:
  build_runner: ^2.4.13
  json_serializable: ^6.8.0
  retrofit_generator: ^9.1.5
  drift_dev: ^2.21.0
  mocktail: ^1.0.4
  integration_test:
    sdk: flutter
```

Riverpod is v2: use `Notifier`, `AsyncNotifier`, `NotifierProvider`, `Provider`, `StreamProvider`.

## Part 1: Scaffold

Commit: `chore: scaffold Flutter project with lints and README`

- `pubspec.yaml`, `analysis_options.yaml` (flutter_lints), `.gitignore`, placeholder `lib/main.dart` and a smoke test.
- Empty folders from the rules section (kept with `.gitkeep`).
- README skeleton and this plan.
- The `android/` folder generated with `flutter create --platforms android --project-name anime_watchlist .`, with `<uses-permission android:name="android.permission.INTERNET"/>` in the main `AndroidManifest.xml`.

## Part 2: Theme

Commit: `feat(ui): Material 3 theme with light and dark mode`

- `lib/ui/theme/app_theme.dart`: light and dark `ThemeData` from `ColorScheme.fromSeed` (one seed color, `useMaterial3: true`).
- `ProviderScope`; `sharedPreferencesProvider` in `lib/di/providers.dart`, overridden in `main()` with an awaited `SharedPreferences.getInstance()`.
- `ThemeModeNotifier` (system, light, dark) saving the choice under the key `theme_mode`.
- Unit test: the notifier restores a saved value (`SharedPreferences.setMockInitialValues`).

## Part 3: Navigation shell

Commit: `feat(ui): bottom-bar navigation shell with go_router`

- `routerProvider` with `StatefulShellRoute.indexedStack` and branches `/discover`, `/list`, `/settings`, shown with a Material 3 `NavigationBar`.
- Top-level routes `/anime/:id` and `/entry/:animeId` (int argument) on the root navigator.
- Placeholder screens, with debug buttons on Discover that open both argument routes.
- Widget test: tabs switch screens and the back button leaves the detail route.

## Part 4: API client

Commit: `feat(data): Jikan API client with typed models`

- Retrofit `JikanApi` in `lib/data/remote/`: `GET /seasons/now`, `GET /top/anime`, `GET /anime` (query `q`), `GET /anime/{id}`; base URL `https://api.jikan.moe/v4`.
- Typed models: `AnimeDto` (id from `mal_id`, titles, image URLs, synopsis, episodes, status, score) and response wrappers (`data` list or object, `pagination`). Field names follow the Jikan v4 documentation; if unsure, make fields nullable.
- `safeCall` helper turning `DioException` into a sealed `AppException` (network, rate limited for HTTP 429, server, parse).
- Unit test: parse a JSON fixture in `test/fixtures/` into `AnimeDto`.

## Part 5: Database

Commit: `feat(data): drift database with anime and list_entries`

- Tables in `lib/data/local/`:
  - `anime`: id (primary key), title, English title, image URL, synopsis, episodes, status, score, last fetched time, nullable `discoverOrder` (feed position).
  - `list_entries`: anime id (primary key, references `anime`), watch status (Watching, Planned, Completed), episodes watched, rating, notes, updated time.
- `AnimeDao` (upsert many, watch Discover feed ordered by `discoverOrder`, watch one by id) and `EntriesDao` (upsert, delete, watch by status joined with `anime`).
- Upsert with `insertOnConflictUpdate`, never `insertOrReplace` (a replace deletes the row and breaks the foreign key). Enable `PRAGMA foreign_keys = ON` when the database opens.
- Tests use `NativeDatabase.memory()`. Unit test: a watch query emits again after an insert.

## Part 6: Repositories and dependency injection

Commit: `feat(data): repositories and Riverpod DI with offline-first refresh`

- Domain models in `lib/data/model/` (`Anime`, `ListEntry`, `EntryWithAnime`, `WatchStatus`). Screens never see drift rows or DTOs.
- `lib/di/providers.dart` provides `Dio`, `JikanApi`, the database (closed on dispose), DAOs, and repositories. It is the only place dependencies are constructed.
- `AnimeRepository`: `watchDiscover()`, `watchAnime(id)`, `refreshDiscover()`, `refreshAnime(id)`, `search(query)`. A refresh fetches `/seasons/now` and upserts rows with their `discoverOrder` in one transaction. Search results are upserted too.
- `EntriesRepository`: `watchByStatus`, `watchEntry(animeId)`, `save`, `delete`.
- `SettingsRepository`: wraps `shared_preferences` for `theme_mode`, `notifications_enabled`, `wifi_only_sync`. Refactor `ThemeModeNotifier` to use it.
- Unit tests with a fake `JikanApi` and an in-memory database: a refresh writes rows and the stream emits them; an API failure leaves cached rows untouched and throws an `AppException`.

## Part 7: Discover screen

Commit: `feat(ui): Discover screen with lazy list and async states`

- Sealed `UiState` (loading, error with retry, empty, data) and a shared `AsyncStateView` in `lib/ui/common/`.
- `DiscoverNotifier` watches `watchDiscover()` and calls `refreshDiscover()` on first load and on pull-to-refresh. Show an error state only when the database is empty; with cached data, show it with a small offline banner.
- `ListView.builder` or `GridView.builder`; posters with `CachedNetworkImage` (placeholder and error image).
- Tapping a card pushes `/anime/:id`. Give each image a semantic label.
- Widget tests with a fake repository: loading, error with retry, empty, data.

## Part 8: Detail screen

Commit: `feat(ui): Detail screen with route argument and Hero animation`

- `DetailNotifier` per anime id watches the anime and its list entry and calls `refreshAnime(id)`.
- Poster, title, synopsis, episodes, status, score; `AsyncStateView` for loading, error, empty.
- `Hero` poster (same tag as the Discover card); synopsis expands with `AnimatedCrossFade` or `AnimatedSize`.
- Button to `/entry/:animeId` labelled "Add to list" or "Edit entry". `Semantics` labels on poster and buttons.
- Widget test: title and synopsis from a fake repository are shown.

## Part 9: My List and entry form

Commit: `feat(ui): My List and add/edit entry form`

- My List: `TabBar` with Watching, Planned, Completed, each a lazy list from `watchByStatus` with its own empty state. Swipe to delete with an undo snackbar.
- Entry form at `/entry/:animeId`: status selector, episodes watched (0 to the episode count when known), optional rating 1-10, notes. Prefill when an entry exists.
- `EntryFormNotifier` owns form state and validation; the widget only renders and sends events.
- Widget tests: a valid form calls `save`; an invalid episode count shows an error.

## Part 10: Debounced search

Commit: `feat(ui): debounced search`

- Search field on Discover. `SearchNotifier` waits 400 ms after the last keystroke, ignores queries shorter than 2 characters, and calls `AnimeRepository.search`.
- Keep previous results on screen while the next request runs; ignore a response for an outdated query. Clearing the field returns to the feed.
- Handle HTTP 429 with a readable message and a retry button.
- Unit test with `fakeAsync`: three quick keystrokes cause one API call; old results stay until new ones arrive.

## Part 11: Settings and lifecycle

Commit: `feat(ui): Settings screen and lifecycle handling`

- Settings screen: theme selector (system, light, dark), "Episode notifications" switch, "Sync on Wi-Fi only" switch, all via `SettingsRepository` and a `SettingsNotifier`. Switches only store values until part 12.
- `AppLifecycleListener` created in the root widget's `initState` and disposed in `dispose`. On resume, call a notifier that runs `refreshDiscover()` if the last refresh is older than 5 minutes.
- Rotation: scroll position (`PageStorageKey`), search text, form fields and selected tab must survive.
- Widget test: toggling a switch saves the value.

## Part 12: Background episode check

Commit: `feat(work): periodic episode check with notifications`

- `workmanager` and `flutter_local_notifications`. Declare `POST_NOTIFICATIONS` in the manifest and set a notification icon (if `android/` exists).
- `lib/work/`: top-level `@pragma('vm:entry-point')` `callbackDispatcher` running `Workmanager().executeTask`. The background isolate cannot reuse UI objects: build its own `Dio` and database connection through a shared factory function. Follow the drift and `drift_flutter` docs for opening one database from two isolates.
- The task loads Watching entries, fetches each anime with at least 400 ms between calls, compares episode count and status with the stored row, updates the database and posts a notification on a difference. Return `false` for network or HTTP 429 errors so WorkManager retries.
- Pure function `detectChanges(old, new)` for the comparison.
- `EpisodeCheckScheduler`: `registerPeriodicTask` with `networkType: unmetered` when Wi-Fi only is on, otherwise `connected`; `cancelByUniqueName` when notifications are off. Call on startup and when either switch changes.
- Request the Android 13+ permission with `AndroidFlutterLocalNotificationsPlugin.requestNotificationsPermission()` when the user turns notifications on; if denied, switch back off and explain.
- "Check now" button (one-off task) in Settings, and a debug-only action that lowers a stored episode count so the next check finds a change.
- Unit test: `detectChanges` reports a changed episode count and an unchanged row.

## Part 13: Adaptive layout

Commit: `feat(ui): adaptive list and detail layout`

- Move the detail content into a reusable `AnimeDetailView(id)`.
- `LayoutBuilder` on Discover: at 600 dp or wider, list on the left and the selected detail on the right via `selectedAnimeIdProvider`; below 600 dp keep pushing `/anime/:id`.
- Widget test: at 900 dp wide both panes are visible; at 400 dp only the list.

## Part 14: Test top-up

Commit: `test: unit and widget tests`

- Shared fakes in `test/helpers/` (`FakeJikanApi`, in-memory database builder, fake repositories); `mocktail` only where a hand-written fake is awkward.
- Fill gaps until there are at least 5 unit tests for state holders and repositories and at least 3 widget tests. Mirror `lib/` folders under `test/`.

## Part 15: Integration test, final analysis, README

Commit: `test: integration test, final analysis and README`

- `integration_test/app_test.dart` with `IntegrationTestWidgetsFlutterBinding`, providers overridden with fakes and an in-memory database. Flow: Discover, tap a card to Detail, "Add to list", fill and save the form, switch to My List, see the entry (3+ screens).
- Review all code for analyzer problems by reading it (no SDK in cloud runs); remove unused imports and dead code.
- Finish the README: why Flutter, API, setup, screenshots placeholders for the developers to fill, and the requirement-to-file table for the 13 core requirements.
- Remove leftover debug code except the documented debug-only action. Run `git grep -iE "api[_-]?key|password|secret"`.

## Core requirements (for the README table)

1 screens (list, detail, form); 2 lazy list with real data; 3 Material 3 theme, light and dark; 6 lifecycle; 7 state holders, no logic in UI; 8 bottom bar plus argument route; 9 loading, error with retry, empty states; 10 REST API with typed models; 11 repository plus dependency injection; 12 database with 2 tables, reactive query, saved setting, offline list; 13 WorkManager task with notification and Android 13+ permission.
