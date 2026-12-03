# Architecture notes

## Layers

| Layer | Contains | Depends on |
|---|---|---|
| Domain | Entities (`WeatherForecast`, `City`, `AppSettings`), repository interfaces, use cases (`GetForecast`, `FindBestWorkWindow`, `GetRainAlert`, `SearchCities`, `GetCurrentLocation`) | nothing (pure Dart) |
| Data | Remote data sources (Dio), local data sources (Hive), JSON parsing, repository implementations | Domain |
| Presentation | Riverpod providers, pages, widgets | Domain (data only through providers) |

Riverpod providers do dependency injection: `dioProvider -> data source ->
repository -> use case -> state provider`. Tests swap any piece with
`overrideWithValue` (e.g. a fake repository in the search widget test).

## Key decisions

**Open-Meteo instead of OpenWeatherMap.** Free, no API key, so there are no
secrets to leak and reviewers can run the app immediately. One provider also
covers geocoding and air quality.

**Cache the raw JSON, not parsed objects.** The same parser handles fresh and
cached data, so there is one code path and one set of tests. Data is always
requested in metric units and converted in the UI, so changing °C/°F never
invalidates the cache.

**Network first, cache as fallback.** Weather goes stale quickly, so fresh
data is preferred. When the network fails the user still sees the last
forecast with a clear "Offline · updated X ago" banner instead of an error.

**Hive with JSON strings, no TypeAdapters.** Avoids code generation and keeps
the build fast. Fine for a few small records per city.

**`FutureProvider.family` per city, kept alive.** Swiping between pages does not
refetch; pull to refresh calls `ref.refresh`. With many cities you would switch
to `autoDispose` plus a timed `keepAlive`.

**Sealed `Failure` hierarchy.** The UI can `switch` on the failure type
(e.g. `LocationFailure.deniedForever` shows "Open app settings").

**Pure-Dart algorithms in the domain.** The planner, rain alert and LRU list
have no Flutter imports, so they are tested quickly and in isolation.

## How this would scale

- **Backend proxy**: put a small API in front of Open-Meteo to add caching (one
  request per city per 10 min shared by all users), rate limiting, and the
  freedom to change providers without an app release.
- **Accounts + sync**: store saved cities in Firestore (as in the task manager
  app); the `CitiesRepository` interface stays the same, only the data layer changes.
- **Notifications**: a background job (WorkManager / BGTaskScheduler) runs
  `GetRainAlert` every hour and posts a local notification.
- **Stale-while-revalidate**: show cache instantly, refresh in the background,
  and expire entries older than e.g. 6 hours.
- **Observability**: Crashlytics + a Dio interceptor that reports API error rates.
