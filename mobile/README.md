# Remate Mobile

The Flutter app for **Remate**, a universal infrared remote that uses your phone
and a small ESP32-C3 IR bridge over Bluetooth Low Energy.

The app keeps an offline IR catalog on the phone, builds pulse waveforms for
supported remotes, and sends them to the ESP32-C3 for transmission. The firmware
only handles raw IR waveforms; all protocol knowledge and remote state live in
the app.

## Features

- Offline catalog of brands, device families, protocols, states, and buttons
- Stateful remotes (for example ACs with temperature/mode/fan state) and
  stateless remotes (button-only TVs, fans, and other devices)
- Dynamic remote UI generated from protocol metadata with per-protocol layout
  overrides
- Searchable, paginated remote selector with brand and family filters
- Bluetooth scan, connect, disconnect detection, and device info reading
- Chunked BLE waveform transfer with CRC-32 validation
- Remate styling: portrait-only, PlusJakartaSans, warm cream/peach/brown theme

## Development

### Requirements

- Flutter with Dart SDK `^3.13.4`
- Android SDK for physical Android devices (BLE is required)
- A Remate ESP32-C3 device running the firmware in `../firmware/` for on-device
  testing

### Get Started

```powershell
flutter pub get
flutter run
```

The app needs Bluetooth permissions and a real device to scan for remotes.

### Project Layout

- `lib/domain/` — contracts, models, and use-case interfaces
- `lib/application/` — use cases and orchestration
- `lib/infrastructure/` — SQLite repositories, IR encoders, DB/logger adapters
- `lib/presentation/` — screens, controllers, theme, and widgets
- `lib/composition/` — dependency wiring, database bootstrap, and BLE service
- `database/migrations/` — bundled SQLite schema and catalog seed migrations
- `docs/technical/` — BLE protocol, infrared catalog/protocol docs, ERD
- `test/` — unit, database, encoder, and BLE wire-format tests

For architecture rules and conventions, see [`AGENTS.md`](AGENTS.md).

### Checks and Builds

```powershell
flutter analyze
flutter test
flutter build apk --release
flutter build apk --release --split-per-abi
flutter build appbundle --release
```

Release builds currently use the debug signing config. Set up a real upload
keystore in `android/app/build.gradle.kts` before publishing to Google Play.
Remember to increase the build number in `pubspec.yaml` (`version: x.y.z+N`)
for every release.

### Documentation

- [`AGENTS.md`](AGENTS.md) — architecture, coding patterns, and contribution
  rules
- [`docs/technical/ble/protocol.md`](docs/technical/ble/protocol.md) — BLE wire
  protocol
- [`docs/technical/infrared/AGENTS.md`](docs/technical/infrared/AGENTS.md) — IR
  protocol and catalog documentation guide
- [`docs/technical/erd.dbml`](docs/technical/erd.dbml) — database schema
