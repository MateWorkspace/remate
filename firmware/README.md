# Remate Firmware

The ESP32-C3 firmware for **Remate**, a universal infrared remote that uses a
phone and a small BLE IR bridge.

The firmware is a raw waveform bridge. It advertises over Bluetooth Low Energy,
accepts chunked infrared pulse waveforms from the Remate mobile app, drives an
IR LED with them, and can capture incoming IR signals from a receiver and send
them back to the app as notifications. It knows nothing about IR protocols or
device state; all catalog data and encoding live in the mobile app.

## Features

- Custom BLE GATT service with chunked waveform writes, device info reads, and
  received-waveform notifications
- CRC-32 and framing validation for every transfer, with 2-second transfer
  timeout and overflow protection
- 38 kHz IR transmit via ESP32-C3 RMT, splitting long pulses across RMT segments
- IR capture via RMT RX with 10 us resolution, 230 ms idle timeout, 4096-pulse
  limit, pulse merging, and a receive indicator LED
- Device identity over BLE: firmware version, protocol version, and hardware MAC

## Hardware and Configuration

- Target: ESP32-C3, ESP-IDF `v6.0.2`
- IR transmit LED: GPIO `4`
- IR receive input: GPIO `6`
- Receive indicator LED: GPIO `5` (active high)
- Flash: 2 MB, DIO, 80 MHz, single-app partition table (no OTA)
- BLE: NimBLE peripheral, one connection, preferred MTU 512
- Advertised name: `remate-<12 lowercase hex MAC digits>`

## Development

### Requirements

- ESP-IDF `v6.0.2` with the ESP32-C3 toolchain
- Python and `esptool` (v5.3.1 for merged images)
- An ESP32-C3 board with the IR LED/receiver wired to the pins above and a
  physical device for BLE testing

### Get Started

```powershell
idf.py set-target esp32c3
idf.py build
idf.py -p PORT flash monitor
```

The bootloader is written at `0x0`, the partition table at `0x8000`, and the
app at `0x10000`. Build outputs are under `build/`.

### Project Layout

- `main/main.c` — startup, queues, RMT init order, and BLE host startup
- `main/include/ble/`, `main/src/ble/` — GATT server, command assembly, device
  info, and receive notifications
- `main/include/irtx/`, `main/src/irtx/` — waveform validation, transmit queue,
  RMT transmitter, and transmit task
- `main/include/irrx/`, `main/src/irrx/` — RMT receiver, capture queue, and
  receive task
- `sdkconfig.defaults` — NimBLE and BLE configuration defaults
- `.clang-format` — C formatting rules

For architecture and coding rules, see [`AGENTS.md`](AGENTS.md).

### Checks and Builds

```powershell
idf.py build
idf.py size
idf.py -p PORT flash monitor
```

To create a single factory image for `0x0`:

```powershell
python -m esptool merge-bin --chip esp32c3 --flash_mode dio --flash_freq 80m --flash_size 2MB `
  0x0 build/bootloader/bootloader.bin `
  0x8000 build/partition_table/partition-table.bin `
  0x10000 build/firmware.bin `
  --pad-to-size 2MB
```

There is currently no automated firmware test suite; verify changes on hardware
with `idf.py monitor` and the Remate mobile app or a BLE client. The included
`pytest_hello_world.py` is leftover ESP-IDF project scaffolding and does not
test this firmware.

### Documentation

- [`../mobile/docs/technical/ble/protocol.md`](../mobile/docs/technical/ble/protocol.md)
  — BLE wire protocol contract
- [`../mobile/docs/technical/infrared/AGENTS.md`](../mobile/docs/technical/infrared/AGENTS.md)
  — IR protocol/catalog documentation guide
- [`../mobile/AGENTS.md`](../mobile/AGENTS.md) — mobile architecture and encoder
  conventions
