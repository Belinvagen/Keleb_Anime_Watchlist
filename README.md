# Anime Watchlist

An Android app for discovering anime, searching the catalog, and tracking what you watch. The list and
search results stay available offline, and a background task notifies you when a show you are watching
gets a new episode. Final project for the Android Development course, demo on 14.12.

## Features

- **Discover**: anime airing this season, with pull-to-refresh and a debounced search bar.
- **Detail**: poster, facts, score, synopsis with "Show more", and your list status.
- **My List**: Watching / Planned / Completed tabs, swipe to delete with Undo.
- **Add / edit form**: status, episodes watched (validated against the total), rating, notes.
- **Settings**: light, dark or system theme; episode notifications; sync on Wi-Fi only.
- **Offline-first**: everything shown comes from a local database; the network only refreshes it.
- **Background check**: WorkManager looks for new episodes every 6 hours and posts a notification.
- **Adaptive layout**: on tablets and phones in landscape (600 dp and wider), Discover shows the list
  and the selected anime side by side.

## Track

Flutter (Dart), with Riverpod for state and dependency injection.

We chose Flutter because one declarative UI toolkit covers everything the course asks for: Material 3
components and dynamic light/dark themes are built in, and a `Notifier` + immutable state works like a
ViewModel with `StateFlow` in Compose. Hot reload made iterating on screens fast. Its test tooling was
the deciding factor: widget tests render real screens without an emulator, so every screen, state
holder and repository is covered by tests that run in about a minute on any laptop. Android-specific
parts (WorkManager, notifications, the Android 13+ permission) are reached through well-maintained
plugins.

## API

[Kitsu](https://kitsu.docs.apiary.io/), a free REST API for anime (JSON:API format). No API key is
needed, so the repository contains no secrets.

| Endpoint | Used for |
| --- | --- |
| `GET /anime?filter[season]=fall&filter[seasonYear]=2026&sort=-userCount` | Discover feed: this season, most popular first (the season comes from today's date) |
| `GET /anime?filter[text]=frieren` | Search |
| `GET /anime/{id}` | Detail page and the background episode check |

Kitsu's answers are converted to the app's own model in the network layer (`AnimeDto`): its status
`current` becomes "Currently Airing", its 0–100 rating becomes a score out of 10, and adult titles are
dropped. The app debounces search (400 ms), keeps a 400 ms gap between calls in the background task,
and turns HTTP 429 into a readable "Too many requests" message with Retry.

The project started on Jikan (a MyAnimeList API). When Jikan's server went down for days in December
2026, the network layer was switched to Kitsu. Thanks to the repository pattern, only `lib/data/remote/`
and the mappers changed; screens, state holders, the database and the background task were untouched.
Database version 2 clears rows saved under the old MyAnimeList ids.

## Setup

1. Install Flutter (stable channel; built with 3.47) and the Android SDK with platform 37.
2. Clone the repository and open the folder.
3. `flutter pub get`
4. Generated code (`*.g.dart`) is committed. After changing a model, table or API interface, run:
   `dart run build_runner build --delete-conflicting-outputs`
5. Start an emulator or connect a phone, then `flutter run`.

On a machine with 8 GB of RAM or less, close other heavy apps before the first Android build. Gradle is
capped at 3 GB in `android/gradle.properties`.

### Checks

```bash
flutter analyze                                  # static analysis, expected: no issues
flutter test                                     # 173 unit and widget tests
flutter test integration_test/app_test.dart      # end-to-end flow (needs a device or emulator)
flutter test --coverage                          # writes coverage/lcov.info (93% of lines)
```

### Trying the background check

Turn on **Settings → Episode notifications** and allow the permission. Add an airing show to
**Watching** and tap **Check now** (the check also runs by itself every 6 hours). When Kitsu reports a
new episode or a status change for that show, a notification such as "Frieren: 11 → 12 episodes"
appears. How changes are detected is covered by `test/work/episode_check_test.dart`.

### Installable APK

```bash
flutter build apk --release      # build/app/outputs/flutter-apk/app-release.apk
```

On a laptop with 8 GB of RAM, add `--target-platform android-arm64` (only the 64-bit ARM version, which
all current phones use): it needs about a third of the memory and time.

The release APK is signed with Flutter's debug key, which is fine for installing it directly on a
phone but not for publishing on Google Play.

## Screenshots

Taken on a Xiaomi phone (Android 17) with live Kitsu data, by `tool/screenshots/screenshots_test.dart`:

```bash
flutter drive --driver=tool/screenshots/driver.dart --target=tool/screenshots/screenshots_test.dart
```

| Discover | Search | Detail | Add to list | My List | Settings |
| --- | --- | --- | --- | --- | --- |
| <img src="docs/screenshots/discover_light.png" width="150" alt="Discover (light theme)"> | <img src="docs/screenshots/search_light.png" width="150" alt="Search (light theme)"> | <img src="docs/screenshots/detail_light.png" width="150" alt="Detail (light theme)"> | <img src="docs/screenshots/form_light.png" width="150" alt="Add to list (light theme)"> | <img src="docs/screenshots/my_list_light.png" width="150" alt="My List (light theme)"> | <img src="docs/screenshots/settings_light.png" width="150" alt="Settings (light theme)"> |
| <img src="docs/screenshots/discover_dark.png" width="150" alt="Discover (dark theme)"> | <img src="docs/screenshots/search_dark.png" width="150" alt="Search (dark theme)"> | <img src="docs/screenshots/detail_dark.png" width="150" alt="Detail (dark theme)"> | <img src="docs/screenshots/form_dark.png" width="150" alt="Add to list (dark theme)"> | <img src="docs/screenshots/my_list_dark.png" width="150" alt="My List (dark theme)"> | <img src="docs/screenshots/settings_dark.png" width="150" alt="Settings (dark theme)"> |

## Requirement coverage

| # | Requirement | Where |
| --- | --- | --- |
| 1 | Screens: list, detail, form | `lib/ui/discover/discover_screen.dart`, `lib/ui/list/list_screen.dart`, `lib/ui/detail/detail_screen.dart`, `lib/ui/entry/entry_screen.dart` |
| 2 | Lazy list with real data | `ListView.builder` in `discover_screen.dart` and `list_screen.dart`, fed by Kitsu through the database |
| 3 | Material 3 theme, light and dark | `lib/ui/theme/app_theme.dart` (`ColorScheme.fromSeed`), `theme_mode_notifier.dart`, theme switch in Settings |
| 6 | Lifecycle | `lib/app.dart` (`AppLifecycleListener`: refresh on resume when data is older than 5 minutes); rotation keeps state (`test/ui/rotation_test.dart`) |
| 7 | State holders, no logic in UI | `*_notifier.dart` in every `lib/ui/<screen>/` folder; screens only render state and forward events |
| 8 | Bottom bar plus argument route | `lib/ui/navigation/app_router.dart` (`StatefulShellRoute` with 3 tabs, `/anime/:id`, `/entry/:animeId`), `app_shell.dart` (`NavigationBar`) |
| 9 | Loading, error with retry, empty states | `lib/ui/common/ui_state.dart` (sealed `UiState`), `async_state_view.dart`, `offline_banner.dart` |
| 10 | REST API with typed models | `lib/data/remote/kitsu_api.dart` (Retrofit), `dto/` (`json_serializable`), `safe_call.dart` + `app_exception.dart` (typed errors) |
| 11 | Repository plus dependency injection | `lib/data/repository/`, `lib/di/providers.dart` (Riverpod; tests override any provider) |
| 12 | Database with 2 tables, reactive query, saved setting, offline list | `lib/data/local/tables.dart` (`anime`, `list_entries` with a foreign key), `entries_dao.dart` (`watchByStatus` join stream), `settings_repository.dart` (`shared_preferences`), offline banner on cached data |
| 13 | WorkManager task with notification and Android 13+ permission | `lib/work/` (`callback_dispatcher.dart`, `episode_check.dart`, `episode_check_scheduler.dart`, `episode_notifications.dart`), `POST_NOTIFICATIONS` in `android/app/src/main/AndroidManifest.xml`, permission request in `settings_notifier.dart` |

**Extras:** debounced search (`search_notifier.dart`), adaptive two-pane layout (`discover_screen.dart`,
`anime_detail_view.dart`), shared-element Hero animation for posters, swipe to delete with Undo, offline
image cache (`cached_network_image`), and accessibility labels for posters, scores and buttons.

## Architecture

```
UI (screens)  ──watch──▶  state holders (Riverpod Notifiers)
                                   │ call
                                   ▼
                            repositories  ──▶  Kitsu API (dio + retrofit)
                                   │
                                   ▼ write / watch (streams)
                            drift database (SQLite)
```

Screens never talk to the network or the database directly; `grep -rE "package:(dio|retrofit|drift)" lib/ui`
prints nothing. Repositories write API results into the database, and screens watch database streams,
so the UI updates by itself and works offline. The background task runs in its own isolate and builds
its own API client and database connection through the same factory functions.

## Project structure

| Folder | Purpose |
| --- | --- |
| `lib/ui/` | Screens, theme, navigation, shared widgets. Renders state only. |
| `lib/data/` | API client, database, repositories, domain models. |
| `lib/di/` | Riverpod providers: the only place dependencies are constructed. |
| `lib/work/` | WorkManager background task and notifications. |
| `test/` | Unit and widget tests, mirroring `lib/`. Shared fakes in `test/helpers/`. |
| `integration_test/` | End-to-end flow: Discover → Detail → form → My List. |
| `docs/` | Implementation plan and README screenshots. |
| `tool/screenshots/` | Takes the README screenshots on a device (`flutter drive`). |
