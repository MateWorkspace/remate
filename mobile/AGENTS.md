# Remate - Mobile

## Project Description

Remate is a Flutter mobile app that turns a phone into a universal infrared remote.
It stores an offline catalog of IR protocols, brands, device families, states, and
buttons; encodes user actions into microsecond pulse waveforms on the phone; and
sends those waveforms over Bluetooth Low Energy to an ESP32-C3 IR bridge. The
firmware only transmits and captures raw waveforms; it has no knowledge of IR
protocols or device state.

Established product constraints:

- App name: `Remate`. Android application ID / namespace: `id.mateworkspace.remate`.
  Dart package: `remate`.
- Portrait only (`launch()` locks `DeviceOrientation.portraitUp`).
- Light theme: white background (`#FFFFFF`), black text (`#000000`),
  primary brown (`#603F26`), tan accent (`#C49A6C`), peach (`#FEDBB5`), cream
  (`#FFEAC5`), plus semantic `powerOn` / `powerOff` colors. Font:
  `PlusJakartaSans` (bundled under `assets/fonts/`). White splash screen.
- Display text uses ` - ` as the separator between two labels
  (for example `Samsung - Air conditioner` or `Brand - Protocol`).
- Version is declared in `pubspec.yaml` as `version: 1.0.0+1`; the build number
  (`+N`) is the Android `versionCode` and must strictly increase for every Play
  Store upload.
- Release builds currently sign with the debug keystore
  (`android/app/build.gradle.kts`); configure a real upload/release keystore
  before shipping.

Commands run from `mobile/`:

```powershell
flutter analyze
flutter test
flutter build apk --release
flutter build apk --release --split-per-abi
flutter build appbundle --release
```

## Code Architecture and Style

The app follows strict dependency inversion with four layers plus a composition
root:

```text
presentation  ->  application  ->  domain  <-  infrastructure
       ^                                                  ^
       +---------------- composition --------------------+
```

Dependencies point inward. Domain has no Flutter or package dependencies;
infrastructure implements domain contracts; application use cases orchestrate
contracts; presentation consumes application use cases and domain models;
composition is the only place that constructs concrete implementations and wires
them together.

General Dart style:

- Modern Dart (`sdk: ^3.13.4`), null-safe, `final class` for concrete value,
  controller, repository, use case, and adapter types; `abstract interface class`
  for contracts and use case interfaces; `abstract final class` for static-only
  namespaces (routes, theme colors, toast).
- `snake_case.dart` file names; one primary public concept per file. Private
  helpers/classes are prefixed with `_` and kept in the same file when only used
  there. Static tags are `static const _tag = '<ClassName>';` and log tags are
  `'$_tag/<operation>'`.
- Relative imports inside `lib/` (no `package:remate/...` self-imports); package
  imports only for `dart:`, `package:flutter`, and third-party packages.
  Prefer relative imports that reflect directory depth.
- Imports are grouped: `dart:`, blank line, `package:flutter` / third-party,
  blank line, local relative imports. `dart format` style is enforced.
- Constructors use named `required` parameters for injected dependencies and
  public fields; immutable models expose `const` constructors and `final` fields.
  Collection getters return `List.unmodifiable(...)` or `Map.unmodifiable(...)`.
- Keep comments sparse and useful: explain intent, data source, or a non-obvious
  protocol rule (for example reference `IRremoteESP8266 ir_Coolix.cpp`), not what
  the code plainly does. Public doc comments (`///`) explain contracts such as
  `RemateToast`, `PulseWriter`, `familyIconFor`.
- Errors: fail fast with `ArgumentError` for invalid input/state, `StateError`
  for missing records/connection/precondition, `UnsupportedError` for documented
  but not-yet-encodable inputs, `FormatException` for malformed data. Do not
  silently guess values. Log errors with context meta and `rethrow` so callers
  keep the stack trace; presentation converts failures into short user-facing
  messages and does not inspect raw exceptions.
- No new state-management or DI packages. Use `ChangeNotifier` controllers and a
  tiny `InheritedWidget` (`AppScope`). Existing dependencies: `sqflite`,
  `sqflite_common_ffi`, `flutter_blue_plus`.

### The Code Flow (The Dependency Inversion)

1. `lib/main.dart` only calls `launch()` from
   `lib/composition/launcher.dart`.
2. `launch()` ensures Flutter bindings, locks portrait orientation, creates the
   `PlainLogger`, opens the SQLite database (`openAppDatabase()`), wires
   infrastructure, awaits application wiring (loads migration SQL from assets),
   then calls `runApp(wirePresentation(...))`.
3. `wireInfrastructure` constructs SQLite repositories, `EncoderMapper`,
   `BleService`, and `CallbackDevice` (which exposes BLE closures through the
   `Device` contract). It returns `InfrastructureDependencies`, typed against
   domain contracts.
4. `wireApplication` constructs concrete use cases
   (`ApplyMigrationUsecase`, `CatalogUsecase`, `DeviceUsecase`) from domain
   contracts and returns `ApplicationDependencies`.
5. `wirePresentation` maps those use cases into `AppDependencies` and returns
   `RemateApp`. `AppScope` provides `AppDependencies` to the widget tree.
6. `SplashPage` runs migrations and Bluetooth preparation before navigating to
   `ConnectionPage`; after connecting it navigates to `RemotePage`.

When adding a feature, define or extend contracts and models in `domain/`,
implement adapters in `infrastructure/`, orchestrate in `application/`, expose
the use case through the wiring classes, and only then consume it in
`presentation/`. Presentation may import concrete application use cases and
domain models; it must never import `lib/infrastructure/` or `lib/composition/`.

### Domain `lib/domain/`

Pure Dart, framework-free core:

- `contracts/repository/`: one `abstract interface class` per repository
  (`BrandRepository`, `FamilyRepository`, `StateRepository`, `ButtonRepository`,
  `ProtocolRepository`, `ProtocolStateRepository`, `ProtocolButtonRepository`,
  `ProtocolStateCurrentRepository`, `BrandFamilyProtocolRepository`,
  `MigrationRepository`) plus `pagination.dart` (re-exports `Page`/`PageRequest`).
  Repository CRUD methods take an optional `{Db? db}` so callers can enlist in a
  transaction. Partial updates are contract types in the same file (for example
  `BrandUpdate`), not schema models; nullable columns use `clearX` boolean flags
  with mutual-exclusion asserts in `toMap()`/constructors.
- `contracts/remate/`: `Device` (low-level BLE/device operations:
  `isConnected`, `sendCommand(List<int> waveform)`, `readDetails`,
  `prepareBluetooth`, `scanDevices`, `connect`, `disconnect`) and `Encoder`
  (`encodeStateless(ProtocolView, button)`,
  `encodeStateful(ProtocolView, target, [previous])`).
- `contracts/utility/`: `Db` (`query`, `execute`, `tx`) and `Logger`
  (`error`, `warn`, `info`, `debug` with `{LogMeta? meta}`).
- `usecases/`: interfaces consumed by presentation
  (`ApplyMigration`, `Catalog`, `Device`). The application layer implements them;
  the domain never imports application code. Note `usecases/remate/device.dart`
  adds `sendStatelessCommand` / `sendStatefulCommand` on top of the low-level
  `contracts/remate/device.dart`.
- `models/schema/`: database row models (`Brand`, `Family`, `State`, `Button`,
  `Protocol`, `ProtocolState`, `ProtocolButton`, `BrandFamilyProtocol`,
  `Migration`) with `const` constructors, `fromMap(Map<String, Object?>)`
  factories, and `toMap()`.
- `models/remate/`: read/use-case models (`ProtocolView`,
  `ProtocolStateEntry`, `ProtocolButtonEntry`, `BrandFamilyProtocolView`,
  `DeviceDetails`, `ScannedDevice`, `Pagination`). `ProtocolView` is the single
  source of truth for what a protocol supports: `states` for stateful protocols,
  `buttons` for stateless protocols.
- `models/logger/`: `LogLevel`, `LogFormat`, and `LogMeta` typedef/utility types.

Rules: keep domain declarative, no Flutter/SQLite/BLE imports, no persistence or
network logic, no logging (the application layer logs).

### Infrastructure `lib/infrastructure/`

Adapters implementing domain contracts:

- Repositories (`repository/<entity>/sqlite.dart` + `sqlite_query.dart`):
  - `sqlite_query.dart` contains pure query builders returning
    `typedef SqlQuery = ({String sql, List<Object?> parameters});`. All SQL is
    parameterized (`?` placeholders), selects list explicit columns, and joined
    view queries alias columns (`ps_protocol_id`, `state_code`, etc.) to avoid
    collisions. `list` / `search` pair a page query (`ORDER BY id LIMIT ? OFFSET ?`)
    with a matching `COUNT(*) AS total` query. `search` escapes `%`, `_`, `!`
    with `ESCAPE '!'`, uses FTS5 `<table>_name_search` when the query has at least
    3 runes (`query.runes.length >= 3`), and falls back to `LIKE` on the base
    table for shorter terms.
  - `sqlite.dart` wraps each builder in a method with the same shape as the
    contract: resolve `activeDb = db ?? this._db`, run the query/queries, map rows
    via `Model.fromMap` / hydrated view builders, return `Page(items, total,
    request)`. Updates with no assignments return the unchanged row; updates that
    affect 0 rows throw `StateError('... was not found.')`; deletes affecting 0
    rows log a warning (`Brand delete affected no rows`). Every catch logs
    `_logger.error('$_tag/<operation>', 'Failed to <operation> ...', meta: {...})`
    with identifying fields and `'error': error.toString()`, then `rethrow`s.
  - Protocol views (`SqliteProtocolRepository.readView` /
    `readViewByCode`) load `ProtocolStateEntry` + `State` rows for stateful
    protocols and `ProtocolButtonEntry` + `Button` rows for stateless protocols.
    Never return both; enforce statefulness from `protocols.statefulness`.
  - Searchable tables (`brands`, `families`, `states`, `buttons`, `protocols`)
    have FTS5 trigram external-content tables `<table>_name_search` maintained by
    triggers.
- Encoders (`remate/encoder/`):
  - `EncoderMapper` is the `Encoder` contract implementation. It validates the
    protocol view against the requested input first (`validateStatelessButton`,
    `validateStateful`), looks up the codec in `statelessCodecs[code]` /
    `statefulCodecs[code]`, validates the waveform via `validateWaveform`, and
    logs/rethrows on failure with protocol, button/state keys, and error meta.
  - Stateless codec files (`stateless/*.dart`) export
    `List<int> encodeButton(String button)`. Stateful codec files
    (`stateful/*.dart`) export `List<int> encodeState(ProtocolView protocol,
    Map<String, Object?> target, Map<String, Object?>? previous)`. Codecs are
    top-level functions matched to `StatelessEncoder` / `StatefulEncoder` in
    `utils/codec.dart`; each file defines its own `supportedStates` set and state
    input constants. Registries live in `stateless/_index.dart` and
    `stateful/_index.dart`, keyed by the exact uppercase database protocol code
    (`NEC`, `SAMSUNG_AC`, `COOLIX`, ...). Do not register a codec under a
    different key; tests compare registry keys with seeded protocols.
  - Encoding rules are strictly documentation-driven. Stateful codecs encode
    state snapshots only; stateless codecs encode buttons only. Use
    `prepareState(...)` to merge defaults, target values, and `previous` state,
    honoring `usePrevious` when a setting must be inherited. When a protocol needs
    a previous value to resolve a direct command/toggle, throw `ArgumentError`
    if it is missing or unchanged/ambiguous rather than guessing. Documented
    buttons or states without a concrete waveform/encoding must throw
    `UnsupportedError` (for example NEC `powerOn`, COOLIX48 `clean`). Never invent
    timings, codes, checksums, or option values.
  - Waveform building uses `PulseWriter` (`mark`, `space`, `bits`, merging
    adjacent same-level pulses, dropping leading spaces and zero durations,
    returning `List<int>` microseconds starting with a mark). Check `utils/frame.dart`
    (`FrameTiming`, `appendFrame`, `withBits`, `field`, `byteSum`, `bit`,
    `reverseBits`, `invertBytePairs`), `utils/state_resolver.dart`,
    `utils/state_input.dart` (`StateInput` extension: `flag`, `flagBit`, `whole`,
    `choice`, `units` for validated map reads), and `utils/validator.dart` before
    writing a codec. Keep `PulseWriter` merges in mind when matching reference
    vectors.
  - Codec tests live in `test/encoder_test.dart`: reference waveforms, state
    validation failures, previous-state requirements, direct command diff rules,
    and a registry/seed consistency test that encodes every documented stateless
    button (allowing `UnsupportedError` only for documented-unsupported entries)
    and checks no stateful protocol has `protocol_button` rows and no stateless
    protocol has `protocol_state` rows.
- Device adapter (`remate/device/callback.dart`): `CallbackDevice` implements the
  low-level `Device` contract from function callbacks, logging/rethrowing each
  failure. Wiring supplies BLE closures from `BleService`.
- Utilities:
  - `utility/db/sqlite_direct.dart` (`SqliteDirectDb`) and
    `utility/db/sqlite_tx.dart` (`SqliteTxDb`) adapt `sqflite` to the `Db`
    contract. `Db.tx` opens a transaction; nested `tx.tx` calls join the outer
    transaction (`SqliteTxDb.tx` invokes the action with itself). Keep SQLite
    usage behind this contract; `sqflite` appears only in `infrastructure/utility/db/`
    and `composition/infrastructure/database.dart`.
  - `utility/logger/plain.dart` and `json.dart` implement `Logger`; output is
    `timestamp LEVEL [tag] message key=value, ...` or JSON. `utils.dart`
    normalizes meta values for output. Never use `print` directly outside these
    loggers.

### Application `lib/application/`

Use case implementations that implement the domain use-case interfaces and own
orchestration, validation boundaries, and error logging:

- `migration/apply/usecase.dart`: `ApplyMigrationUsecase` parses asset filenames
  to numeric versions (`^(\d+)[_-]?(.*)$`), rejects duplicate versions, sorts by
  version then filename, runs version 0 bootstrap only when the `migrations`
  table does not exist, then applies each higher version in its own transaction
  together with updating the single `migrations` row. Statements come from
  `migration_statements.dart` (`splitMigrationStatements`): one statement per
  line; trigger bodies start with `CREATE TRIGGER ` and end at a line equal to
  `END;`; trailing incomplete statements throw `FormatException`. Logs
  `_tag/apply` with the failing version/filename and rethrows.
- `remate/catalog/usecase.dart`: `CatalogUsecase` delegates catalog reads/searches
  to repositories and logs/rethrows each failure. Methods that can return many
  rows paginate internally when needed: `readProtocolStates` loads pages of 100;
  `searchBrandFamilyProtocols` loads all pages of 500 and filters by brand/family/
  protocol name or code containing the lowercased trimmed query, then slices the
  requested page. Add new catalog queries here only, keeping SQL in repositories.
- `remate/device/usecase.dart`: `DeviceUsecase` owns command sending.
  - `sendStatelessCommand(protocolId, button)` loads the `ProtocolView`, encodes
    with `encoder.encodeStateless`, and sends the waveform through `device`.
  - `sendStatefulCommand(protocolId, targetState)` loads the view, builds
    `previousState` from `protocolState.currentValue ?? defaultValue` decoded as
    JSON, encodes with `encoder.encodeStateful`, sends the waveform, and only
    then persists target values through `ProtocolStateCurrentRepository`. It
    persists non-null, non-transient states, JSON-encoding values. Transient
    keys are keys ending in `Toggle`, `pressToggle`, `buttonReleased`, and
    `sensorUpdate`; never persist those as current device state.
  - Also proxies connection/scan/details methods with logging and rethrow.
- Every public use case method wraps work in `try/catch`, logs
  `logger.error('$_tag/<method>', 'Failed to ...', meta: {...})`, and rethrows.
  Do not add user-facing copy here.

### Presentation `lib/presentation/`

Flutter UI layer, organized under `lib/presentation/app/`:

- `app.dart`: `RemateApp` sets title `Remate`, hides the debug banner, applies
  `buildRemateTheme()`, starts at `AppRoutes.splash`, uses `generateAppRoute`,
  wraps `AppScope` dependencies, and installs a scroll listener that dismisses
  `RemateToast` when a vertical scroll moves down.
- `di.dart`: `AppDependencies` holds the three concrete application use cases;
  `AppScope.of(context)` reads them via `InheritedWidget` (asserts scope exists).
- `router.dart`: `AppRoutes` constants (`/`, `/connect`, `/remote`) and a switch
  in `generateAppRoute` mapping routes to pages with injected use cases. Navigate
  with `pushReplacementNamed` / `pushNamedAndRemoveUntil`; no navigation package.
- `theme.dart`: single source of theme tokens. Use `RemateColors.*` constants
  rather than raw `Color(...)` values in widgets. `buildRemateTheme()` configures
  Material 3 light colors, `PlusJakartaSans`, app bar, cards (cream, radius 20,
  zero elevation), inputs (cream fill, radius 16, brown focus), filled buttons
  (brown, full-width 54 height, radius 18), chips, bottom sheets (white, top
  radius 28, tan drag handle), dividers, and snack bars. Keep visual decisions in
  this theme where they are global.
- Feature pages and controllers:
  - `remate/splash/`: `SplashPage` + `SplashController` run migration then
    `prepareBluetooth()`, show loading or a `StatusView` error with `Retry`, and
    replace route to `/connect` when ready.
  - `remate/connection/`: `ConnectionPage` + `ConnectionController` scan for
    `remate-` devices, deduplicate/sort by MAC suffix, support pull-to-refresh
    (`Retry` via `StatusView` when empty), select one device, connect, show
    success toast `Remate connected`, and replace route to `/remote`.
    `widgets/device_tile.dart` renders each entry.
  - `remate/remote/`: `RemotePage` + `RemoteController` own the selected protocol
    view, local state map, sending flag, unexpected-disconnect detection, and
    error/disconnect event serials. `RemoteSelectorController` powers
    `widgets/remote_selector_sheet.dart`: loads brands/families, debounces search
    300 ms, pages `listBrandFamilyProtocols` / `searchBrandFamilyProtocols` in
    pages of 12, guards stale async results with a generation counter, dedupes by
    `brandId/familyId/protocolId`, and loads more near the end of the scroll.
    `layout/` builds the dynamic remote (`RemoteLayoutSpec`,
    `RemoteControlSpec`, `RemoteControlKind`) from protocol metadata:
    stateful states are grouped into Power / Climate / Fan & swing / Timers /
    Controls based on state code sets; stateless buttons into Power / Navigation /
    Colors / Light / Timers / Buttons. `remote_layout_profiles.dart` holds
    per-protocol section/control ordering overrides. `widgets/dynamic_remote.dart`
    renders the resulting controls; keep it metadata-driven rather than
    protocol-specific.
- Controller pattern (used across all controllers):
  - Extend `ChangeNotifier`; constructor injects concrete use cases with named
    parameters (or positional single dependency); fields private with `_`.
  - Track `bool _disposed = false`, call `_notify()` which checks `!_disposed`
    before `notifyListeners()`, and guard async continuations with
    `if (_disposed) return;`. Cancel subscriptions/timers in `dispose()`.
  - Expose read-only getters and `List.unmodifiable` collections.
  - User-facing errors are fixed short strings (for example
    `Could not send the command. Please try again.`), set `_error`, and increment
    an event counter (`errorSerial`, `disconnectSerial`) so the page's listener
    reacts exactly once. Pages schedule `RemateToast.showError` in a
    `WidgetsBinding.instance.addPostFrameCallback`, check `mounted`, then
    `setState(() {})` on every controller change.
  - For optimistic state toggles, snapshot the previous map, update UI state,
    call the use case, and restore on failure. Disable controls while
    `sending`/`connecting`/`disconnecting`; ignore repeated actions while busy.
  - Connection watch in `RemoteController` polls `isConnected()` every 2 seconds
    while on the remote page, ignores intentional disconnects, and bumps
    `disconnectSerial` once on unexpected loss. Page shows a non-dismissible
    `AlertDialog` (`Connection lost`) and returns to `/connect` with
    `pushNamedAndRemoveUntil`.
- Widget and visual conventions:
  - Pages are `StatefulWidget` that create their controller in `initState`, add a
    listener, and remove/dispose in `dispose`; subwidgets are `StatelessWidget`.
  - Use `SafeArea`, `Scaffold`, white scaffold background, brown text, cream
    surfaces, peach borders, large rounded corners (14-28), and soft or zero
    elevation. Main remote content and toast constrain width to 480.
  - Primary actions use `FilledButton`; retry/empty states use `StatusView` with
    an icon or existing illustration asset, optional action label. Feedback uses
    `RemateToast` (single toast at a time, error 4 s / success 2.5 s, tap or
    scroll-down to dismiss), not `SnackBar`. Existing assets live in
    `lib/presentation/app/shared/assets/` (`remate_icon.png`, `no_data.png`,
    `think.png`, `surprised.png`, `good.png`, etc.); reference assets with full
    `lib/presentation/...` paths as existing pages do. `familyIconFor(slug)` maps
    family slugs to material icons with a generic fallback.
  - Copy is concise, friendly English, sentence case, no jargon or exception text:
    headings like `Connect your Remate!`, `Choose remote`, labels like
    `Not selected`, `Search remotes`, `All brands`, and messages ending with a
    period where they are full sentences. Use ` - ` between labels.
  - Accessibility: interactive custom controls include `Semantics` where
    appropriate (power button), disabled controls lower opacity (`0.55`) and
    disable callbacks rather than disappearing.

### Composition `lib/composition/`

The composition root and the only layer allowed to know concrete
implementations across layers and platform packages:

- `launcher.dart`: bootstrap order is fixed — bindings, portrait lock, construct
  logger, open DB, `wireInfrastructure`, await `wireApplication`, `runApp` with
  `wirePresentation`. If adding a startup dependency, wire it through these
  functions instead of reaching from presentation into infrastructure.
- `infrastructure/wiring.dart`: creates every `Sqlite*Repository`,
  `EncoderMapper`, `BleService`, and `CallbackDevice`, and exposes them through
  `InfrastructureDependencies` typed against domain contracts.
- `application/wiring.dart`: creates use cases from `InfrastructureDependencies`
  and the logger; returns `ApplicationDependencies`. `migration_queries.dart`
  loads all `database/migrations/*.sql` assets from `AssetManifest` sorted by
  asset key, mapping filename to contents.
- `presentation/wiring.dart`: builds `AppDependencies` for `RemateApp`.
- `infrastructure/database.dart`: `openAppDatabase()` calls `sqfliteFfiInit()`,
  opens database file `remate.db` in the platform databases directory using the
  FFI factory (bundled SQLite with FTS5 support), and returns `SqliteDirectDb`.
- `infrastructure/ble.dart`: `BleService` implements the BLE central protocol
  and keeps pure protocol helpers at top level for testability
  (`buildWaveformTransfer`, `crc32`, `parseDeviceDetails`). Follow
  `docs/technical/ble/protocol.md` for every byte/framing change; keep helper
  functions pure so `test/ble_wire_test.dart` can verify the worked example.
  Current behavior: scan filters advertised names starting with `remate-`;
  connect discovers the Remate service/characteristics, uses
  `mtuNow - 3` (minimum 20) as ATT write payload; writes are serialized through
  a write queue; commands write the 16-byte header then chunks sequentially with
  response. The IR receive notify characteristic (`...0003`) is documented and
  implemented in firmware but not yet subscribed/decoded in `BleService`.

## Database and the ERD `database/migrations/, docs/technical/erd.dbml`

- SQLite offline catalog schema lives in `database/migrations/NNNNN_description.sql`
  (currently `00000` through `00036`), bundled as Flutter assets via
  `pubspec.yaml` (`database/migrations/`). Migrations are append-only: never edit
  an applied migration; add a new file with the next zero-padded number and a
  snake_case description. Keep `test/application_usecase_test.dart`'s expected
  latest version in sync when adding migrations.
- One SQL statement per statement block; each statement ends on its own line with
  `;`; trigger bodies start with `CREATE TRIGGER ` and end with a line exactly
  `END;` (see `splitMigrationStatements`). The migration runner wraps each file
  in a transaction and records one `migrations` row (`version`, `name`,
  `applied_at`). Version 0 is bootstrap-only and runs only if the table exists
  check fails.
- Seed migrations (`00004` onward) insert catalog data. Brands/families are
  seeded by slug/name (IDs auto-assigned); protocol seeds use stable numeric IDs
  referenced by `protocol_state`, `protocol_button`, and
  `brand_family_protocols`. Stateful protocols get `protocol_state` rows only;
  stateless protocols get `protocol_button` rows only. A cleanup migration
  (`00036`) removed `protocol_button` rows for stateful protocols; keep this
  invariant.
- Search: searchable base tables have `<table>_name_search` FTS5 external-content
  virtual tables with `tokenize='trigram'` and `ai`/`ad`/`au` triggers; when
  adding a searchable table, add the virtual table and all three triggers to the
  migration and mirror it in `docs/technical/erd.dbml`.
- `docs/technical/erd.dbml` is the readable ERD (tables, columns, indexes,
  checks, refs, notes) and should stay in sync with migrations; its rendered
  companion is `docs/technical/erd.dbdiagram`. Update ERD documentation in the
  same change as schema migrations.
- Schema model classes in `lib/domain/models/schema/` mirror table columns
  exactly (snake_case map keys, `fromMap`/`toMap`); hydrated view types live in
  `lib/domain/contracts/repository/` or `models/remate/` and are built in
  repositories, not in presentation.
- Tests: `test/sqlite_db_test.dart` covers `Db` contract and transactions;
  `test/sqlite_repository_test.dart` covers CRUD, paging, search, views, logging;
  `test/application_usecase_test.dart` applies all migrations from disk and checks
  command/state orchestration; `test/encoder_test.dart` applies all migrations
  and checks every seeded protocol has a codec with matching statefulness.

## Technical Documentation

### BLE `docs/technical/ble`

`docs/technical/ble/protocol.md` is the authoritative wire contract between the
mobile app (central) and the ESP32-C3 firmware (peripheral). Update it together
with any change to UUIDs, framing, payload encoding, checksum, MTU behavior,
device info, or error handling, and keep its worked example consistent with
`test/ble_wire_test.dart`.

Key facts to preserve:

- Base UUID `72656d61-7465-426c-8000-000000000000`, service UUID equals base,
  command write `...0001`, device info read `...0002`, IR receive notify
  `...0003`.
- Advertised name `remate-<12 lowercase hex digits of hardware MAC>`; clients
  filter/scan by prefix in the app, while protocol docs say service UUID is the
  service filter.
- Command transfer: 16-byte header (`52 4D`, version `01`, type `00`, chunk count
  `N` uint16 LE, chunk size `S` uint16 LE, total size `T` uint32 LE, CRC-32
  uint32 LE) followed by `N` raw chunk writes with Write With Response. Payload is
  `T` bytes of `uint32` little-endian pulse durations (microseconds), alternating
  mark/space starting with mark, `4 <= T <= 16384`, at most 4096 pulses, each
  duration > 0. `N = ceil(T / S)`, `S <= ATT_MTU - 3`. CRC is CRC-32/ISO-HDLC over
  payload bytes only (`0xEDB88320`, init/final XOR `0xFFFFFFFF`). Errors discard
  the transfer; no application-level error response in v1. Writes time out after
  2 s on firmware.
- Device info returns fixed 10 bytes: protocol version, firmware major/minor/
  patch, 6-byte hardware MAC in display order.
- IR receive notifications reuse the same 16-byte header + chunk framing on
  characteristic `...0003`; firmware captures use 100 kHz RMT resolution,
  ~230 ms idle gap, 4096-pulse/16384-byte cap, omit terminal idle gap; no client
  subscription means captured waveforms are discarded. Mobile RX notification
  handling is not implemented yet.
- Documentation style: wrap prose near 80 columns, preserve section order, use
  tables for GATT layout/header fields/errors, and keep multi-byte endianness
  stated explicitly.

### Infrared `docs/technical/infrared`

`docs/technical/infrared/AGENTS.md` is the mandatory guide for the IR
documentation tree; read it before adding or editing protocol/catalog documents.
Summary of its rules and how they connect to code:

- `references/` holds raw/preprocessed source material (Arduino-IRremote,
  IRremoteESP8266, datasheets, captures) with title, origin URL, and retrieval or
  extraction notes. Cite exact local file/symbol/section from protocol and
  catalog docs.
- `protocol/` has one document per protocol named `xxxx_protocol_name.md`
  (four-digit stable ID, lowercase underscore name), with `0000_toc.md` as the
  table of contents. Every protocol document must use the required template
  headings verbatim and in order (`Overview`, `Signal and Timing`, `Frame Layout`,
  `Commands and Buttons`, `Device State`, `Encoding and Transmission`,
  `References` last) and begin with
  `**Statefulness:** Stateful.` or `**Statefulness:** Stateless.` using the
  classification rules in that AGENTS file (state-carrying commands, toggles,
  device/remote state tracking => Stateful; self-contained commands/repeat
  handling/within-frame state => Stateless; waveform replay formats classified as
  the format with note that wrapped signal may carry state). Mark unavailable
  details `Unknown` / `Unverified` and say `Not applicable.` where relevant; never
  invent values.
- `catalog/` maps brands to protocols one document per brand named
  `xxxx_brand_name.md` with `0000_toc.md`, required headings (`Overview`,
  `Protocol Mappings`, `References` last), and a table with columns
  `Device Family | Device Models | Remote Models | Protocol | Evidence`. Use
  broad consistent family labels; link protocol entries to `protocol/` docs and
  cite evidence. Write `Unknown` for missing identifiers; one row per
  source-supported mapping.
- Code alignment: `protocols.statefulness` in DB seeds, encoder registries
  (`stateful/_index.dart` / `stateless/_index.dart`), and protocol docs must
  agree. State/button codes referenced in docs map to database `states.code` /
  `buttons.code` and to codec inputs (`supportedStates`, `encodeButton` switch
  cases). Stateful protocols encode target/previous state only; stateless
  protocols encode buttons only. Ambiguous or unverified documented controls stay
  unsupported (`UnsupportedError`) rather than being approximated.
- When adding a protocol or button, update (in order): reference/source notes,
  protocol doc and TOC if needed, migration seed rows and any brand/family
  mapping, schema/ERD if needed, codec implementation, registry entry, and tests
  that exercise the new vectors/validation. Run `flutter analyze` and
  `flutter test`.
