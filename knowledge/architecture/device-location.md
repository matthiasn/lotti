---
type: Architecture
title: Device location
description: How a new entry gets its geolocation — platform routing, the native sources on each platform without Google Play Services, permission, timeouts and the IP fallback — and how its place is named without a network.
resource: ../../lib/utils/location.dart
tags: [location, geolocation, permissions, android, ios, macos, linux, fdroid, privacy]
status: stable
generated: { by: claude-code/opus-5, at: 2026-12-31T18:00:00Z }
stale_after: 2027-01-11
sources:
  - id: device-location
    resource: ../../lib/utils/location.dart
    title: DeviceLocation and the Linux backends
    last_modified: 2026-09-22
  - id: native-location
    resource: ../../lib/services/native_location.dart
    title: NativeLocationSource, AppleLocationSource, AndroidLocationSource
    last_modified: 2026-09-22
  - id: android-plugin
    resource: ../../android/app/src/main/kotlin/com/matthiasn/lotti/LottiLocationPlugin.kt
    title: LottiLocationPlugin (AOSP LocationManager)
    last_modified: 2026-09-22
  - id: geolocation-service
    resource: ../../lib/logic/services/geolocation_service.dart
    title: GeolocationService
    last_modified: 2026-08-02
  - id: ip-geolocation
    resource: ../../lib/services/ip_geolocation_service.dart
    title: IpGeolocationService
    last_modified: 2026-05-31
  - id: place-names
    resource: ../../lib/services/place_name_service.dart
    title: PlaceNameService
    last_modified: 2026-12-31
  - id: cities
    resource: ../../lib/map/cities.dart
    title: Cities, the towns
    last_modified: 2026-12-31
  - id: borders
    resource: ../../lib/map/borders.dart
    title: Borders, the land borders
    last_modified: 2026-12-31
  - id: place-files
    resource: ../../lib/map/place_files.dart
    title: PlaceFiles, the one download
    last_modified: 2026-12-31
---

# What asks for a location, and when

A location is read **once per entry, when it is created**, and never
overwritten. A wrong one can be taken off on the
[map of its day](../features/daily_os_next/ui-surfaces.md#the-map-tab)
(`JournalRepository.removeGeolocation`), and nothing reads another. The upsert leaves out
what is null, so `upsertJournalDbEntity` clears the coordinate columns itself. Entry creation calls `PersistenceLogic.addGeolocation`, which hands
off to [`GeolocationService`](../../lib/logic/services/geolocation_service.dart)
fire-and-forget: the entry is saved first, and the geolocation arrives later
as an ordinary update. The service guards against two concurrent reads for the
same entry and skips an entry that already has a geolocation.

`GeolocationService` owns an optional
[`DeviceLocation`](../../lib/utils/location.dart), registered in
[`get_it.dart`](../../lib/get_it.dart) on every platform except Windows, which
records no location at all.

# Routing

![Routing](diagrams/device-location-1.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
flowchart TD
  %% draw: {"focal":["G"]}
    A[DeviceLocation.getCurrentGeoLocation] --> B{record_location flag on?}
    B -- no --> Z[null: nothing recorded]
    B -- yes --> C{platform}
    C -- Windows --> Z
    C -- Linux --> L["LinuxLocationBackend<br/>xdg portal in Flatpak,<br/>GeoClue otherwise"]
    C -- Android --> N1["AndroidLocationSource<br/>→ LottiLocationPlugin"]
    C -- "iOS / macOS" --> N2["AppleLocationSource<br/>→ geolocator_apple (CoreLocation)"]
    C -- other --> IP
    L -- fix --> G[Geolocation with geohash, timezone, UTC offset]
    N1 -- fix --> G
    N2 -- fix --> G
    L -- "error / timeout" --> IP[IP geolocation]
    N1 -- "null or error" --> IP
    N2 -- "null or error" --> IP
    IP -- found --> G
    IP -- "both services fail" --> Z
```

</details>

- The platform is read from the flags in
  [`utils/platform.dart`](../../lib/utils/platform.dart), not `Platform.*`, so
  tests pin it and every branch runs on any host.
- `defaultNativeLocationSource()` makes the native choice; a test injects its
  own `NativeLocationSource` instead.
- Every native read is bounded by `LocationConstants.locationTimeout` (10 s).
- A native **null** means an expected outcome — permission refused, location
  switched off, no valid fix — and falls back silently. A native **error** is
  logged under `LogDomain.location` / `native_location_fallback` before
  falling back.

# No Google Play Services

**Nothing may link Google Play Services' fused location provider**, because the
Android build has to run on de-Googled phones and be buildable for F-Droid.
That rules out the `location` and `geolocator` packages as they ship: both
pull in `play-services-location` on Android.

- **Android** is open source end to end: the AOSP `LocationManager` with
  AndroidX, through the app's own plugin.
- **Linux** uses xdg-desktop-portal and GeoClue, also open source.
- **iOS and macOS** get the location from CoreLocation, Apple's own
  proprietary framework, through the open-source `geolocator_apple` plugin —
  the Apple implementation behind `geolocator`, used without the front-end
  package that would drag its Android side in. No third-party SDK sits in
  between.

One consequence is visible to users: **Lotti never asks to switch location
services on.** Android's in-app prompt for that is a Play Services API, and
Apple platforms have none. With services off, entries get the IP fallback.

# Apple: `AppleLocationSource`

1. Location services off → null, without touching permission.
2. Permission `denied` (never decided) → ask once. Anything but `whileInUse` or
   `always` afterwards → null. `deniedForever` is never re-asked.
3. `getCurrentPosition` with the timeout as `timeLimit`; a timeout throws.
4. CoreLocation's "invalid" markers are not stored as measurements:
   - negative horizontal accuracy means the coordinates themselves are invalid
     → null, no fix;
   - altitude is kept only when its vertical accuracy is positive — otherwise
     it is a 0 placeholder, not sea level;
   - a negative course, speed or speed accuracy means unknown → null field.

Usage strings live in `ios/Runner/Info.plist` and `macos/Runner/Info.plist`;
the macOS sandbox entitlement is `com.apple.security.personal-information.location`.

# Android: `LottiLocationPlugin`

An in-app plugin registered in `MainActivity`, next to the timezone and health
plugins, on the channel `com.matthiasn.lotti/location`. `AndroidLocationSource`
calls `getCurrentLocation` with a `timeoutMs` argument and gets back a map of
the fix, or null.

![Android: LottiLocationPlugin](diagrams/device-location-2.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
stateDiagram-v2
  %% draw: {"focal":["AnsweredFix"]}
    [*] --> CheckPermission
    CheckPermission --> Requesting: fine or coarse already granted
    CheckPermission --> AwaitingDialog: undecided, activity attached
    CheckPermission --> AnsweredNull: no activity to ask from
    AwaitingDialog --> Requesting: user grants either
    AwaitingDialog --> AnsweredNull: user refuses, or activity detached
    Requesting --> AnsweredNull: location off, or no eligible provider
    Requesting --> Racing: one request per eligible provider
    Racing --> AnsweredFix: first provider returns a fix
    Racing --> LastKnown: every provider returned nothing
    Racing --> LastKnown: timeout
    Racing --> AnsweredError: permission revoked mid-request
    LastKnown --> AnsweredFix: a fix at most 15 min old
    LastKnown --> AnsweredNull: none that recent
    AnsweredFix --> [*]
    AnsweredNull --> [*]
    AnsweredError --> [*]
```

</details>

- **Permission.** `ACCESS_FINE_LOCATION` and `ACCESS_COARSE_LOCATION` are
  declared in the app manifest and requested together, so Android 12+ can
  offer "approximate". Calls that arrive while the dialog is up queue behind
  it rather than opening a second one. A rotation keeps them queued; losing
  the activity answers them null.
- **Providers are raced, not ranked.** Eligible are Android's own fused
  provider (API 31+, part of AOSP), the network provider when enabled, and GPS
  when enabled *and* precise permission was granted. All are asked at once,
  each with its own `CancellationSignal` (a signal holds one cancel listener,
  so a shared one would stop only the last request); the first real fix wins
  and cancels the rest. Committing to one provider is unsafe on de-Googled
  phones, whose network provider can report itself enabled with nothing
  behind it.
- **Timeout.** A main-thread timer cancels every request. Then, or when every
  provider has come back empty, the freshest last-known fix from any enabled
  provider stands in if it is at most 15 minutes old.
- `FOREGROUND_SERVICE_LOCATION` is removed from the merged manifest: location
  is only ever read in the foreground.

# Linux

The Flatpak build asks through the xdg-desktop-portal Location portal, so
the app appears under the desktop's location permissions. A build run outside
Flatpak talks to GeoClue directly, because the portal refuses unsandboxed
callers. Both backends are closed after every read, and a failing close never
discards a fix it already produced.

# IP fallback

[`IpGeolocationService`](../../lib/services/ip_geolocation_service.dart) asks
`ipapi.co`, then `ip-api.com`, each with a 5 s timeout, and records the
result with a fixed ~50 km accuracy. **This sends the device's public IP
address to a third party**, and it is what every platform falls back to
whenever location recording is on and the native path yields nothing. The
recording flag is the one switch that stops both.

# The name of the place

[`PlaceNameService`](../../lib/services/place_name_service.dart) gives every
journal row with coordinates its `city`, `region` and `country`. The towns and
the borders it needs are on the device: [`PlaceFiles`](../../lib/map/place_files.dart)
downloads them **once**, 6 MB, when there is first something to name, and
checks them. After that no network is needed. The map of an open entry shows them in the line under it
(`EntryDetailFooter`), and the entry's menu takes the location off again, names
included (`confirmRemoveLocation`).

![The name of the place](diagrams/device-location-3.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
stateDiagram-v2
    [*] --> Unnamed: row written with coordinates
    Unnamed --> Named: on land, or within 50 km of it
    Unnamed --> Nowhere: out at sea, the names are empty
    Named --> Unnamed: written with other coordinates
    Nowhere --> Unnamed: written with other coordinates
    Named --> [*]: geolocation removed
    Nowhere --> [*]: geolocation removed
```

</details>

- Without the files, entries wait without names. After a failure the next pass
  asks again when the network is back, or with a write ten minutes later
  (`PlaceNameService.retryAfter`), not with each write.
- **The closest town does not decide the country.** `Cities.placeAt` starts at
  the closest one and `Borders.regionAt` follows the borders on the way from
  there: the last one says which region the entry is in. Then the town is
  chosen among those of that region. Imported posts and an event made from a
  post get their town the same way. A post imported without the files has none
  in its text.
- A line of the list without a name is a spot far from any town, so that the
  Sahara and Greenland have a country too. Such an entry has an empty `city`.
- **The names are columns, not part of the entry**, so they are neither synced
  nor in the JSON: each device derives them, and naming years of entries bumps
  no vector clock
  ([ADR 0249](../../docs/adr/0249-the-place-of-an-entry-is-derived-on-every-device.md)).
- One pass serves new, imported, synced and old entries. It runs at start and
  after every announcement on `UpdateNotifications.updateStream`, asks for rows
  with a latitude and a NULL `country` (partial index
  `idx_journal_place_unnamed`) and does nothing when there are none. The lookup
  runs on another isolate, and neither file is kept in memory.
- `upsertJournalDbEntity` clears the names when the coordinates change or go.
- Latitude 0 is a source without a fix and is never named.
- The pass also fills a missing geohash. `toDbEntity` computes one when the
  entry's is empty; it has twelve characters everywhere.
- **New data does not reach entries that have names.** Rebuilding it
  with `tool/cities/build_places.py` means a new version on R2, its checksums in
  `PlaceFiles`, and a schema step that sets `country` to NULL. Old versions
  stay on R2 for older apps.
