# SkyCast - Weather for Gig Workers

![CI](https://github.com/ishansrivastav-gh/skycast/actions/workflows/ci.yml/badge.svg)

A Flutter weather app built with **Clean Architecture + Riverpod**. Besides
the usual forecast, it has a **Gig Work Planner** that tells delivery and
ride-hailing workers the **best 3-hour window to work outdoors**, plus rain
alerts, offline mode and multiple saved cities.

Weather data comes from the free [Open-Meteo](https://open-meteo.com) REST API.
**No API key is needed**, so the app runs right after cloning and there are no
secrets in the repository.

> Screenshots / demo GIF: add to `docs/` and link here.

## Features

**Weather**
- Current conditions: temperature, feels-like, high/low, description, icon
- Next 24 hours (scrollable strip) with rain chance + a temperature trend chart
- 7-day forecast with a min/max range bar scaled across the week
- Details: humidity, wind (speed + compass direction), UV index, air quality (US AQI),
  sunrise, sunset, pressure, visibility
- Dynamic background gradient for each condition and for day / night

**For gig workers**
- **Gig Work Planner**: best 3-hour block in the next 12 hours (lowest rain, comfortable temperature)
- **Rain alert**: "Rain likely in 2 h (70%) - carry a raincoat"

**Cities & location**
- City search with **debounce** (one API call per pause in typing, not per keystroke)
- Recent searches (last 5, **LRU** list)
- Saved cities: swipe between them, reorder by drag, swipe to delete with **Undo**
- Current location (GPS) with full permission handling: GPS off, denied, permanently denied, timeout

**Reliability**
- **Offline-first**: last forecast per city is cached in Hive; offline you see
  cached data with a banner "Offline · showing data from 2 h ago"
- Loading skeletons (shimmer), error states with Retry, pull to refresh
- Optional data (air quality) never breaks the screen if it fails

**UI**
- Material 3, light / dark / system theme
- Responsive: single column on phones, two columns on tablets and landscape (≥ 840 px)
- °C / °F and km/h / mph, saved across launches

## Architecture

Clean Architecture, feature-first, **Riverpod** for state management and DI.

```
lib/
  core/          network (Dio), errors (Failure), storage (Hive), theme, router, utils, shared widgets
  features/
    weather/     forecast, air quality, work planner, rain alert, home + city pages
      domain/        entities, repository interface, use cases (pure Dart)
      data/          remote + local data sources, JSON model, repository implementation
      presentation/  providers, pages, widgets
    cities/      geocoding search, saved cities, recent searches (LRU)
    location/    GPS + permissions
    settings/    units, theme, "use my location"
```

Dependency rule: `presentation -> domain <- data`. The domain layer has no
Flutter, Dio or Hive imports, so all business logic is unit-tested in isolation.

**Data flow for a forecast**

```
CityWeatherPage -> forecastProvider(city) -> GetForecast -> WeatherRepository
                                                             |-- remote (Open-Meteo via Dio)  -> on success: cache raw JSON
                                                             '-- local  (Hive)                -> on network error: cached copy
```

**Error handling**: data sources throw `NetworkException` / `ServerException`;
the repository converts them into a sealed `Failure` (`NetworkFailure`,
`ServerFailure`, `CacheFailure`, `LocationFailure`), so the UI never sees raw
Dio or platform errors.

See [ARCHITECTURE.md](ARCHITECTURE.md) for design decisions and how this would scale.

## Algorithms (DSA)

| Where | Technique | Complexity |
|---|---|---|
| Gig Work Planner (`find_best_work_window.dart`) | Sliding window over hourly scores | O(n) time, O(1) space (vs O(n·k) brute force) |
| Recent searches (`recent_searches.dart`) | Fixed-size LRU list (move-to-front + evict last) | O(k), k = 5 |
| City search (`debouncer.dart`) | Debouncing | fewer API calls |
| 7-day range bars | Min/max normalisation across the week | O(n) |

Hour score = rain chance (%) + 5 × (degrees outside 18-32 °C). The window with
the lowest total wins; ties keep the earliest window. A test checks the
sliding window against a brute-force search.

## Tech stack

Flutter 3 · Dart 3 · flutter_riverpod · dio · hive · geolocator · go_router ·
fl_chart · shimmer · equatable · intl · mocktail

## Getting started

Requirements: Flutter 3.27 or newer.

```bash
# macOS / Linux / Git Bash
./setup.sh

# Windows PowerShell
powershell -ExecutionPolicy Bypass -File .\setup.ps1

flutter run
```

The setup script generates the `android/` and `ios/` folders and adds the
Internet and location permissions (AndroidManifest.xml, Info.plist).

Build an APK: `flutter build apk --release`

## Tests

```bash
flutter analyze
flutter test
```

- Unit: sliding-window planner (incl. brute-force comparison), rain alert,
  JSON parsing (fixture), repository online / offline / cache / error paths
  (mocktail), LRU recent searches, unit + compass + date helpers, debouncer, settings
- Widget: search (debounce makes one API call, results, offline error state),
  Gig Work Planner card

CI (GitHub Actions) runs format check, analyze and tests on every push and pull
request, and builds a release APK on `main`.

## Future scope

- Rain alerts as push notifications (background fetch with WorkManager)
- Home-screen widget
- Hourly precipitation radar map
- Localization (Hindi, Tamil)
- Sync saved cities across devices (Firebase, like the task manager app)

## Credits

Weather data by [Open-Meteo.com](https://open-meteo.com/) (CC BY 4.0).
