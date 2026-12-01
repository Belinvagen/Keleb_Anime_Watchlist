# Anime Watchlist

An Android app for discovering anime, searching the catalog, and tracking what you watch. The list and
search results stay available offline. Final project for the Android Development course, demo on 14.12.

> Status: work in progress. Sections marked _TODO_ are filled in as the app is built (see `docs/PLAN.md`).

## Track

Flutter (Dart), with Riverpod for state and dependency injection.
_TODO: one paragraph on why Flutter was chosen._

## API

[Jikan v4](https://docs.api.jikan.moe/), an unofficial REST API for MyAnimeList. No API key is needed.

## Setup

1. Install Flutter (stable channel) and an Android emulator or device.
2. Clone the repository and open the folder.
3. If the `android/` folder is missing, generate it once without touching the existing code:
   `flutter create --platforms android --project-name anime_watchlist .`
4. `flutter pub get`
5. Generate code (once the data layer exists): `dart run build_runner build --delete-conflicting-outputs`
6. `flutter run`

Checks: `flutter analyze` and `flutter test`.

## Screenshots

_TODO: light and dark screenshots._

## Requirement coverage

_TODO: table that names the file for each of the 13 core requirements._

## Project structure

| Folder | Purpose |
| --- | --- |
| `lib/ui/` | Screens, theme, navigation, shared widgets. Renders state only. |
| `lib/data/` | API client, database, repositories, domain models. |
| `lib/di/` | Riverpod providers: the only place dependencies are constructed. |
| `lib/work/` | WorkManager background task and notifications. |
| `test/` | Unit and widget tests. |
| `docs/` | Implementation plan. |
