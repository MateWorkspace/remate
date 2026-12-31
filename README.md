# Remate

**One phone. One tiny bridge. All your infrared remotes, finally retired.**

Remate turns a phone into a universal infrared remote. The app keeps an offline
catalog of IR devices, brands, and protocols, turns your taps into raw infrared
pulse patterns, and beams them over Bluetooth Low Energy to a palm-sized
ESP32-C3 bridge. The bridge blinks those pulses out through an IR LED — no
cloud, no Wi-Fi, no "smart" hub required.

It works the other way too: the bridge can listen to existing IR remotes,
capture their signals, and send the raw waveform back to the app.

```text
  ┌─────────────────┐        Bluetooth LE        ┌──────────────────┐
  │   Remate app    │  ──── chunked waveforms ───▶│   ESP32-C3 IR    │──▶ 📡 IR LED
  │  (Flutter)      │◀─── captured waveforms ─────│   bridge         │◀── 📥 IR receiver
  └─────────────────┘                            └──────────────────┘
```

The bridge is deliberately simple: it only sends and captures raw waveforms.
All the clever parts — protocols, device state, catalogs, and encoding — live
in the app, where they are easy to update.

## What can it do?

- **Browse remotes offline** — brands, device families, protocols, and buttons
  are stored in a local SQLite catalog with fast name search.
- **Handle fancy remotes** — stateful devices like air conditioners remember
  temperature, mode, and fan settings; simple button-only remotes work too.
- **No screen? No problem** — the remote UI is generated from protocol
  metadata, with custom layouts where a remote needs one.
- **Talk to the bridge** — scan, connect, read firmware details, and recover
  gracefully when the connection drops.
- **Reliable IR hand-off** — waveforms travel in checked chunks with CRC-32
  validation, then the ESP32-C3 transmits them at 38 kHz.
- **Capture IR signals** — the ESP32-C3 can record incoming pulses and notify
  the app, ready for future learning features.

## How it works

1. You pick a brand, family, and protocol in the app.
2. The app reads the protocol from its offline catalog, merges any current
   device state, and encodes the command as a list of pulse durations.
3. The waveform is sliced into BLE chunks with a small header and checksum.
4. The ESP32-C3 reassembles and validates it, then transmits the pulses on its
   IR LED.
5. In the other direction, the ESP32-C3 captures pulses from an IR receiver and
   sends them back as BLE notifications.

## Meet the hardware

The whole device is open hardware, and the complete **v1 design** lives in
[`device/v1/`](device/v1/). It is a tiny USB-C powered board built around an
ESP32-C3 module:

- **ESP32-C3-MINI-1-N4** — the Wi-Fi/BLE brain running the Remate firmware
- **USB-C 24-pin port + AMS1117-3.3** — power and programming
- **3× IR26-21C IR LEDs** driven through a 2N2222 transistor — a strong,
  wide-angle IR blaster
- **IRM-H638T IR receiver** — listens for signals from your old remotes
- **Red TX LED + green RX LED** — visual feedback for transmit and capture
- **Two M2 mounting holes** — because a remote that rolls behind the couch is
  technically still a remote, but not a very useful one

| Design file | What it is |
| --- | --- |
| [`schematic.pdf`](device/v1/schematic.pdf) | Full circuit schematic |
| [`pcb.pdf`](device/v1/pcb.pdf) | PCB layout drawing |
| [`gerber.zip`](device/v1/gerber.zip) | Gerber files ready for fabrication |
| [`bom.xlsx`](device/v1/bom.xlsx) | Bill of materials with part numbers |
| [`pick_and_place.xlsx`](device/v1/pick_and_place.xlsx) | Assembly placement data |
| [`pcb_front.png`](device/v1/pcb_front.png) / [`pcb_back.png`](device/v1/pcb_back.png) | Board renders |

![Remate v1 PCB front](device/v1/pcb_front.png)

## Repository map

| Path | What's inside |
| --- | --- |
| [`mobile/`](mobile/README.md) | Flutter app: catalog, IR encoders, BLE client, and remote UI |
| [`firmware/`](firmware/README.md) | ESP32-C3 ESP-IDF firmware: BLE server, IR transmitter, and IR receiver |
| [`device/`](device/v1/) | Complete hardware design: schematic, PCB, Gerber, BOM, placement, and renders |
| [`mobile/docs/technical/ble/protocol.md`](mobile/docs/technical/ble/protocol.md) | The BLE wire contract shared by both sides |
| [`mobile/docs/technical/infrared/`](mobile/docs/technical/infrared/AGENTS.md) | Infrared protocol and catalog documentation |
| [`mobile/docs/technical/erd.dbml`](mobile/docs/technical/erd.dbml) | Database schema reference |

## Getting started

You can work on the two halves independently, or together for the full magic.

### Mobile app

Requires Flutter with Dart SDK `^3.13.4` and an Android device with Bluetooth.

```powershell
cd mobile
flutter pub get
flutter run
```

More details, feature notes, and build commands: [`mobile/README.md`](mobile/README.md).

### Firmware

Requires ESP-IDF `v6.0.2` and an ESP32-C3 board wired to the IR LED, IR receiver,
and indicator LED (pins are listed in [`firmware/README.md`](firmware/README.md)).

```powershell
cd firmware
idf.py set-target esp32c3
idf.py build
idf.py -p PORT flash monitor
```

More details, wiring, and factory-image instructions: [`firmware/README.md`](firmware/README.md).

## Good to know

- **Offline by design:** once installed, the catalog lives on your phone.
- **Release signing:** mobile release builds still use the debug keystore until
  a real upload keystore is configured in `mobile/android/app/build.gradle.kts`.
- **Receive notifications:** the firmware already captures IR and emits
  notifications; the mobile app currently uses the transmit path and does not
  subscribe to receive notifications yet.

## Documentation

- [`mobile/AGENTS.md`](mobile/AGENTS.md) — mobile architecture, coding patterns,
  encoders, database, and contribution rules
- [`firmware/AGENTS.md`](firmware/AGENTS.md) — firmware architecture, BLE and IR
  module behavior, and C/ESP-IDF conventions
- [`mobile/docs/technical/ble/protocol.md`](mobile/docs/technical/ble/protocol.md)
  — BLE GATT layout, framing, and device info
- [`mobile/docs/technical/infrared/AGENTS.md`](mobile/docs/technical/infrared/AGENTS.md)
  — IR protocol documentation rules and templates

## License

See [`LICENSE`](LICENSE).
