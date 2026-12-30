# Remate - Firmware

## Project Description

Remate firmware runs on an ESP32-C3 and turns the board into a Bluetooth Low
Energy (BLE) infrared bridge. It does not know IR protocols or device state. The
mobile app encodes actions into raw pulse waveforms and sends them over BLE; the
firmware transmits those pulses through an IR LED and can capture incoming IR
pulses from a receiver and send them back to the mobile app as a notification.

The project is a small, flat ESP-IDF application (C) with two feature areas:

- BLE peripheral: custom GATT service for chunked waveform writes, device info
  reads, and chunked received-waveform notifications.
- IR bridge: RMT-based transmitter and receiver with FreeRTOS tasks and queues.

Established product constraints:

- Target: ESP32-C3 (`CONFIG_IDF_TARGET="esp32c3"`), ESP-IDF `v6.0.2`.
- Flash: 2 MB, DIO, 80 MHz, single-app partition table without OTA
  (`CONFIG_PARTITION_TABLE_SINGLE_APP`, `partitions_singleapp.csv`), partition
  table at `0x8000`; app starts at `0x10000`, bootloader at `0x0`.
- No `boot_app0.bin` or OTA data partitions are used.
- Firmware version macros live in `main/include/ble/read_info.h`
  (`FIRMWARE_VERSION_MAJOR/MINOR/PATCH`, currently `1.0.0`) and are reported in
  the device info characteristic. Bump them for firmware releases.
- BLE protocol version is `IRTX_PROTOCOL_VERSION` (`1`) in
  `main/include/irtx/validate.h`; change it only for an incompatible wire
  change and update the protocol document at the same time.
- Pins and timing constants are defined in headers, not scattered in `.c`
  files: transmit GPIO `4` (`TRANSMIT_PIN`), receive GPIO `6` (`RECEIVE_PIN`),
  receive indicator LED GPIO `5` (`RECEIVE_LED_PIN`, active high, 80 ms pulse),
  IR TX carrier 38 kHz at 33% duty, IR TX resolution 1 MHz, IR RX resolution
  100 kHz (10 us ticks), idle timeout 230 ms, glitch filter 2 us.

Commands run from `firmware/` with ESP-IDF exported:

```powershell
idf.py set-target esp32c3
idf.py build
idf.py -p PORT flash monitor
idf.py size
```

Build outputs are `build/firmware.bin` (app at `0x10000`),
`build/bootloader/bootloader.bin` (`0x0`), and
`build/partition_table/partition-table.bin` (`0x8000`). If a merged factory
image is needed, use `esptool` v5.3.1:

```powershell
python -m esptool merge-bin --chip esp32c3 --flash_mode dio --flash_freq 80m --flash_size 2MB `
  0x0 build/bootloader/bootloader.bin `
  0x8000 build/partition_table/partition-table.bin `
  0x10000 build/firmware.bin `
  --pad-to-size 2MB
```

## Code Architecture and Style

This is a direct, module-oriented C codebase, not a layered application. Each
module owns one job, exposes a small header in `main/include/<module>/`, and
keeps its state in `static` variables in `main/src/<module>/`. Cross-module
communication uses explicit init functions, task/queue APIs, and small
callback-facing functions.

```text
main.c
  ├─ ble/server.c        GATT service, GAP events, advertising
  │    ├─ ble/command.c      chunked waveform write state machine
  │    ├─ ble/read_info.c    10-byte device info payload
  │    └─ ble/rx_notify.c    received-waveform notification framing/state
  ├─ irtx/queue.c        validated, copied transfer queue -> irtx_task
  │    └─ irtx/task.c    dequeues, validates, transmits, frees payload
  │         ├─ irtx/validate.c   header/CRC/pulse validation
  │         └─ irtx/transmit.c   RMT TX channel, carrier, symbol expansion
  └─ irrx/handler.c      RMT RX channel, ISR block capture, LED timer
       └─ irrx/queue.c   symbol block queue -> irrx_task
            └─ irrx/task.c  durations, framing, notify via ble/rx_notify.c
```

Style and conventions (`.clang-format` is authoritative):

- Google-based C style, 4-space indentation, no tabs, pointer attached to type
  (`const char* TAG`), braces required on all control blocks, no single-line
  function/if/loop bodies, aligned consecutive declarations/assignments.
- File naming: `snake_case.c` and `snake_case.h`; headers use `#pragma once`.
  Headers are in `main/include/<module>/` and included as
  `"<module>/<file>.h"`. Public headers include only what their prototypes need.
- Types end in `_t`; globals are `static` and prefixed `s_`; public constants and
  pins are `UPPER_SNAKE_CASE` macros in headers. Each `.c` file defines
  `static const char* TAG = "<module>";`.
- Comments explain non-obvious hardware/protocol constraints only (for example
  the shared RMT group resolution, terminal idle space, little-endian pulse
  buffer assumption). Do not narrate obvious code.
- Error handling: public functions return `esp_err_t` and log failures with
  `ESP_LOGE(TAG, ...)` before returning; invalid arguments are rejected with
  `ESP_ERR_INVALID_ARG`, wrong states with `ESP_ERR_INVALID_STATE`, malformed
  data/sizes with `ESP_ERR_INVALID_SIZE`/`ESP_ERR_INVALID_CRC`/`ESP_ERR_NOT_SUPPORTED`.
  Init functions clean up partially created resources on failure. Hot loops and
  validation routines log once at the failure point; callers log context.
- Memory: only two things are heap-allocated long-term (IR TX/RX task/queue
  buffers); dynamic buffers are short-lived and must be freed on every path
  (including error paths). The IR TX queue copies each payload, so the caller's
  buffer does not need to outlive `irtx_queue_enqueue`; the IR RX task owns its
  pulse buffer and passes a pointer synchronously to `ble_rx_notify_send`.
- Concurrency: BLE callbacks and tasks run in different FreeRTOS contexts. Keep
  hand-off through queues; guard shared BLE notification state with
  `portENTER_CRITICAL`/`portEXIT_CRITICAL` (`portMUX_TYPE`). Do not block in the
  BLE host callback unnecessarily; command assembly is fast, IR TX is queued.
- Logging uses ESP-IDF `ESP_LOG*` with the module `TAG`. Keep log lines concise
  and include identifiers/counts/error names (`esp_err_to_name(err)` or NimBLE
  `rc`). Never use `printf` for runtime logging.
- Adding a source file requires adding it to `SRCS` in `main/CMakeLists.txt`.
  Add only required IDF components to `PRIV_REQUIRES`; current ones are `bt`,
  `nvs_flash`, `esp_driver_rmt`, `esp_driver_gpio`, `esp_timer`,
  `esp_hw_support`. Root `CMakeLists.txt` enables `MINIMAL_BUILD`.
- Configuration goes in `sdkconfig.defaults` (current settings: NimBLE only,
  one peripheral connection, preferred MTU 512, device name room 24 chars).
  Avoid hand-editing generated `sdkconfig` unless the change should also be
  mirrored in `sdkconfig.defaults`; keep both consistent when changing
  defaults. Do not re-enable Bluedroid or central/observer roles.

### The Code Flow (Init and Task Flow)

Boot order in `app_main()` (`main/main.c`) is significant:

1. Initialize NVS (`nvs_flash_init`, erasing/reinitializing on
   `ESP_ERR_NVS_NO_FREE_PAGES` or `ESP_ERR_NVS_NEW_VERSION_FOUND`).
2. Initialize both queues: `irtx_queue_init()`, then `irrx_queue_init()`.
3. Initialize IRRX before IRTX: `irrx_handler_init()` then
   `irtx_transmit_init()`. ESP32-C3 shares one RMT group clock/resolution; the
   RX divider (100 kHz) and TX divider (1 MHz) must be applied in this order so
   the group ends at the expected 20 MHz source. Do not reorder.
4. Start tasks: `irtx_task_start()` (priority 5, 4 KB stack), then
   `irrx_task_start()` (priority 4, 4 KB stack). Transmit and receive paths are
   independent.
5. Initialize NimBLE (`nimble_port_init`), set `ble_hs_cfg` callbacks, call
   `ble_server_init()`, `ble_store_config_init()`, and start the NimBLE host
   task with `nimble_port_freertos_init(ble_host_task)`.
6. On NimBLE sync (`ble_on_sync`), start advertising. Advertising setup finds
   the GATT characteristic handles (`ble_rx_notify_init`), validates the device
   MAC-derived name, and advertises the 128-bit service UUID in advertising
   data and the name in scan response data. On disconnect or failed connection,
   reset BLE command assembly and restart advertising.

Runtime data flow:

- **TX**: Mobile writes 16-byte header then chunks to command characteristic
  (`...0001`, Write With Response). `ble_command_handle_write` assembles into a
  static payload buffer, checks timeouts and chunk sizes, and on completion
  enqueues a transfer. `irtx_task` dequeues, re-validates header/CRC/pulses,
  expands microsecond pulses into RMT symbols, and waits for transmission.
  On transmit/validation failure the task clears queued transfers so stale
  commands do not play later.
- **RX**: RMT RX ISR captures 64-symbol blocks, sends them to an 8-slot queue,
  and rearms the receiver on `is_last`. Queue overflow sets a dropping flag
  until the frame ends; the resulting overflow block makes the task discard
  the whole frame. `irrx_task` converts symbols to durations, starts on the
  first mark, merges adjacent same-level segments, caps at
  `IRTX_MAX_PULSES` (4096), drops the terminal idle space, and if a BLE client
  is subscribed sends the waveform through `ble_rx_notify_send`. If no client
  is subscribed, the capture is logged and dropped.
- **Device info**: Read of characteristic `...0002` builds 10 bytes: protocol
  version, firmware major/minor/patch, and 6-byte base MAC in display order.

### BLE `main/include/ble/`, `main/src/ble/`

- `server.h`/`server.c`: primary service UUID and GATT table. Service UUID is
  base `72656d61-7465-426c-8000-000000000000`; characteristics are command
  write `...0001`, device info read `...0002`, receive notify `...0003` (all
  custom 128-bit UUIDs generated by `BLE_UUID128_INIT` little-endian macros).
  `ble_server_gatt_access` dispatches reads/writes by characteristic UUID,
  copies mbufs to a flat buffer, and calls the handlers. Write callback returns
  `0` even when the command is rejected, because protocol v1 has no
  application-level error response; errors are logged and reset the
  in-progress transfer. Maximum accepted write is `IRTX_MAX_PAYLOAD_SIZE`.
  Device name is `remate-<12 lowercase hex MAC digits>` (base MAC from
  `esp_read_mac(..., ESP_MAC_BASE)`); advertising data contains flags and the
  full service UUID, scan response contains the complete name. Keep the exact
  name/prefix and UUIDs aligned with mobile.
- `command.h`/`command.c`: single static in-progress transfer state (only one
  connection allowed). A write is treated as a header when its length is 16
  and the first two bytes are `0x52 0x4D`; otherwise it is a chunk for the
  active transfer. While active, any write arriving more than 2 seconds after
  the previous write discards the stale transfer before processing. A new valid
  header discards an incomplete transfer. Chunk lengths are checked exactly
  (all chunks equal `chunk_size`, final chunk is the remainder); payload
  accumulation is bounded by `IRTX_MAX_PAYLOAD_SIZE`. On completion it copies
  header+payload into the queue and resets state. Header parse enforces:
  magic, protocol version, waveform command type, non-zero chunk count/size,
  `chunk_size <= ATTU - 3` (fallback 20), total size multiple of 4 in
  `4..16384`, and `chunk_count == ceil(total_size / chunk_size)`.
- `validate.h`/`validate.c`: pure validation helpers. `irtx_crc32` is
  CRC-32/ISO-HDLC (`0xEDB88320`, initial/final XOR `0xFFFFFFFF`) over payload
  bytes only. `irtx_parse_header` reads little-endian fields.
  `irtx_validate_transfer` rechecks header, payload length, CRC, and rejects
  zero-duration pulses. Keep these functions pure so they can be reused by both
  queue enqueue and transmit/task paths.
- `read_info.h`/`read_info.c`: firmware version macros, `READ_INFO_SIZE` 10,
  MAC retrieval, and payload construction. `ble_read_info_get_mac` is also
  used by advertising name generation.
- `rx_notify.h`/`rx_notify.c`: notification state machine and chunked sender.
  State (`initialized`, `connected`, `subscribed`, `conn_handle`,
  `value_handle`, `mtu`) is protected by a critical section. Ready means
  initialized + connected + subscribed + non-zero value handle. MTU is clamped
  to at least 23 (`BLE_ATT_MTU_DFLT`); chunk max is `mtu - 3` (minimum 20).
  `ble_rx_notify_send` validates non-null pulses, non-zero pulse count,
  `<= IRTX_MAX_PULSES`, and non-zero durations, then sends the same 16-byte
  header format followed by chunks via `ble_gatts_notify_custom`; pulses are
  serialized little-endian (ESP32 is little-endian, but the code builds bytes
  explicitly). `ENOMEM`/`EBUSY` notification failures retry every 10 ms up to
  50 times; disconnect/subscription loss aborts with
  `ESP_ERR_INVALID_STATE`. Notifications have no application-level ack; a
  failed send is logged by the receive task. Do not notify unless
  `ble_rx_notify_is_ready()` is true.
- GAP events in `server.c` must reset state on disconnect
  (`ble_rx_notify_on_disconnect`, `ble_command_reset`) and restart advertising.
  MTU updates and subscribe/unsubscribe events feed `rx_notify` state.

### IR Transmit `main/include/irtx/`, `main/src/irtx/`

- `transmit.h`/`transmit.c`: owns the RMT TX channel and copy encoder. Init
  creates the channel on `TRANSMIT_PIN` (1 MHz resolution, 64-symbol memory
  block, queue depth 4), applies a 38 kHz / 33% duty carrier, creates a copy
  encoder, and enables the channel. On failure unwind in reverse order.
  `irtx_transmit` validates the transfer, splits any pulse longer than 32767 us
  into multiple RMT segments, packs alternating mark (level 1) / space (level 0)
  segments into `rmt_symbol_word_t` symbols, and transmits with
  `loop_count = 0`. Max symbols is 65535; timeout is total duration + 1 s,
  capped at 60 s. Symbol memory is heap-allocated per call and freed on all
  paths. Do not change the 32767 us segment limit without accounting for RMT
  symbol duration width.
- `validate.h`/`validate.c`: shared wire constants and validators. Protocol
  version 1 header is 16 bytes: `52 4D`, version, type `0`, chunk_count u16 LE,
  chunk_size u16 LE, total_size u32 LE, CRC-32 u32 LE. Payload is uint32 LE
  pulse durations in microseconds, alternating mark/space starting with a mark,
  4..16384 bytes (`IRTX_MAX_PULSES = 4096`), each duration non-zero.
- `queue.h`/`queue.c`: 8-slot FreeRTOS queue of `irtx_transfer_t`. Enqueue
  validates first, deep-copies payload, and waits up to 100 ms for space; on
  timeout frees the copy and returns `ESP_ERR_TIMEOUT`. `receive` returns the
  queue copy; the consumer must call `irtx_transfer_free`. `clear` frees every
  queued payload. Keep ownership rules clear when editing.
- `task.h`/`task.c`: single transmit worker. Dequeues forever, validates again
  (defensive, catches corrupted queued data), transmits, frees payload. On
  validation failure clears the queue; on transmit failure logs and clears the
  queue so stale transfers are dropped. Always frees the dequeued transfer.

### IR Receive `main/include/irrx/`, `main/src/irrx/`

- `handler.h`/`handler.c`: owns RMT RX channel, LED timer, and ISR state.
  Config is active-low input (`flags.invert_in = 1`), 100 kHz resolution,
  64-symbol memory block, 2 us glitch filter, 230 ms idle timeout, partial RX
  enabled (`en_partial_rx = 1`). The ISR copies up to 64 symbols per block into
  a static queue block and sends it from ISR; if the queue is full it sets
  `s_dropping` and keeps dropping until `is_last`, then attempts to enqueue one
  overflow marker block (and clears dropping only if that enqueue succeeds).
  On `is_last`, rearm `rmt_receive` in the callback; if that fails, store
  `s_rearm_error` and let the task retry through `irrx_handler_recover()` on
  timeout/after processing. Init sets up LED GPIO (active-high, defaults off)
  and an `esp_timer` one-shot 80 ms LED pulse; `irrx_handler_indicate_frame()`
  turns the LED on and restarts the timer on the first block of a capture.
  Init must run before IRTX init due to the shared ESP32-C3 RMT group.
- `queue.h`/`queue.c`: 8-slot queue of `irrx_block_t` (64 symbols, count,
  `is_last`, `overflow`). Only ISR/task access; receive timeout is returned as
  `ESP_ERR_TIMEOUT`. Keep block size small and `IRRX_BLOCK_SYMBOLS` aligned
  with the RMT memory block symbol count (64). Clearing queue is used on
  deinit.
- `task.h`/`task.c`: allocates one 4096-pulse buffer with `malloc`, then loops
  on queue receive (100 ms timeout, during which it calls recover). It drops
  overflow blocks/frames, converts each RMT symbol's `duration0/1` to
  microseconds using `IRRX_TICK_US`, ignores leading spaces, merges adjacent
  same-level segments and saturates/flags overflow if duration addition
  overflows or pulse count exceeds 4096. On `is_last`, it removes the final
  space (the line-idle period before capture timeout) if the count is even,
  drops empty frames, and sends through `ble_rx_notify_send` only when
  `ble_rx_notify_is_ready()`. It logs captures and send failures, then resets
  frame state. The terminal space rule and mark-start invariant are required
  to match the mobile TX encoding.

### Headers, Build, and Project Files

- `main/main.c`: NVS, queues, IRTX/IRRX init and task startup, NimBLE host
  setup/callbacks, `ble_server_init()`, and NimBLE host task start. Keep startup
  failure paths freeing previously initialized modules and returning.
- `main/include/`: public module headers. `main/src/`: implementations. There
  are no other source directories; avoid adding a framework/layer structure for
  a small feature.
- `main/CMakeLists.txt`: `idf_component_register` lists every source file,
  `PRIV_REQUIRES`, and `INCLUDE_DIRS "include"`. If you add a source/header,
  update this file.
- `CMakeLists.txt`: minimal build with ESP-IDF project name `firmware`.
- `sdkconfig.defaults`: NimBLE-only settings, one connection, peripheral +
  broadcaster, MTU 512, name max 24. `sdkconfig` is the generated/committed
  current config; keep defaults in sync when a setting should affect fresh
  builds. `sdkconfig.ci` and `pytest_hello_world.py` are leftover ESP-IDF
  hello-world scaffold files and do not test this firmware; do not rely on
  their `Hello world!` expectation. There is currently no automated firmware
  test suite; verify on hardware with `idf.py monitor` and a BLE client/mobile
  app, and add host-side pure tests for validators/framing if practical.
- `.clang-format`: Google base, indent 4, no tabs, unlimited column width,
  pointer left, braces inserted, definition blocks separated.
- Reuse the existing module boundaries: wire protocol logic belongs in
  `ble/`, pulse framing/validation in `irtx/`, RMT capture in `irrx/`, and
  driver/hardware setup in the corresponding module. Do not put protocol
  parsing in `main.c` or IR timing in `server.c`.

## Technical Documentation

The mobile repository is the documentation home for the wire contract and IR
catalog/protocol specifications. Firmware changes must stay aligned with it:

- [`../mobile/docs/technical/ble/protocol.md`](../mobile/docs/technical/ble/protocol.md)
  is the authoritative BLE wire contract. It covers GATT layout, advertised
  name, 16-byte header, chunking, CRC-32, device info, receive notifications,
  capture limits, and error cases. Update it whenever firmware changes UUIDs,
  header fields, framing, checksums, MTU behavior, device info, or notification
  behavior. The worked example is mirrored by `mobile/test/ble_wire_test.dart`.
- [`../mobile/docs/technical/infrared/AGENTS.md`](../mobile/docs/technical/infrared/AGENTS.md)
  governs the IR protocol/catalog documents. Firmware intentionally has no IR
  protocol knowledge; only raw waveform timing is exchanged. Protocol/state
  classification belongs in the mobile catalog and encoder, not firmware.
- Firmware-specific facts to keep in sync between code, `read_info.h`,
  `sdkconfig.defaults`, and docs: firmware version `1.0.0`, protocol version
  `1`, service/characteristic UUIDs, advertised name format, pins (`4` TX,
  `6` RX, `5` LED), RMT resolutions, carrier settings, pulse/chunk limits.
- Documentation style in the mobile repo: wrap prose near 80 columns, preserve
  section order, use tables for GATT/header/error fields, state multi-byte
  endianness explicitly, and mark unknown/unverified details rather than
  inventing values.
