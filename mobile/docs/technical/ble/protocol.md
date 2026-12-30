# Remate BLE protocol

## Overview

This document defines the Bluetooth Low Energy (BLE) GATT interface between the
Remate mobile app (central) and the Remate IR bridge firmware on an ESP32-C3
(peripheral).

The mobile app encodes IR commands into pulse waveforms and sends them to the
device over a write characteristic. The device only converts the received
waveform into an IR transmission; it does not know about IR protocols or
device state.

Protocol version 1 defines these characteristics:

| Direction | Purpose |
| --- | --- |
| Mobile to ESP32-C3 | Chunked waveform write |
| ESP32-C3 to mobile | Device info read (firmware version and hardware MAC) |
| ESP32-C3 to mobile | Chunked waveform notification (captured IR signal) |

The IR receive notification characteristic is optional for clients: clients
that only transmit waveforms do not need to subscribe to it.

All multi-byte integer fields in this document are unsigned and
little-endian, unless stated otherwise.

## GATT layout

All UUIDs are custom 128-bit UUIDs derived from the shared base
`72656d61-7465-426c-8000-000000000000`.

### Primary service

| Field | Value |
| --- | --- |
| Service UUID | `72656d61-7465-426c-8000-000000000000` |

The device advertises this service UUID in connectable undirected advertising
data. It also advertises the device name `remate-<mac>`, where `<mac>` is the
12 lowercase hexadecimal digits of the hardware MAC address (the same base MAC
reported by the device info characteristic) with no separators. For example,
MAC `AA:BB:CC:DD:EE:FF` is advertised as `remate-aabbccddeeff`.

Clients discover the device by filtering for the service UUID. The device name
is informational and must not be used as the service filter.

### Characteristics

| Characteristic | UUID | Properties | Defined in v1 |
| --- | --- | --- | --- |
| Waveform command | `72656d61-7465-426c-8000-000000000001` | Write | Yes |
| Device info | `72656d61-7465-426c-8000-000000000002` | Read | Yes |
| IR receive | `72656d61-7465-426c-8000-000000000003` | Notify | Yes |

The waveform command characteristic uses Write with Response (ATT Write
Request), not Write Without Response. The client must wait for the write
response before sending the next write. This provides pacing and confirms that
each ATT write was received.

No pairing or bonding is required in protocol version 1.

### ATT MTU and write size

The client may negotiate a larger ATT MTU; the default ATT MTU is 23 bytes,
giving a 20-byte maximum ATT write payload. The client must use the negotiated
`ATT_MTU - 3` as the upper bound for any single write.

The waveform command consists of one 16-byte header write followed by chunk
writes. The header fits within the minimum 20-byte ATT payload and can always
be sent before MTU negotiation. Chunk writes are sized by the client and
declared in the header.

## Waveform command characteristic

### Transfer sequence

A transfer consists of:

1. One header write (exactly 16 bytes).
2. `N` chunk writes in order, each carrying a contiguous piece of the encoded
   waveform payload, where `N` is the chunk count from the header.

The header is not counted in `N`. No per-chunk index is sent; the receiver
relies on the ordered, acknowledged BLE writes.

The waveform payload is the concatenation of the `N` chunk values. The payload
is the mobile encoder's output: a list of pulse durations in microseconds,
alternating mark (IR carrier on) and space (IR carrier off), starting with a
mark. Each duration is encoded as one `uint32` in little-endian byte order, in
list order. For example, pulse list `[9000, 4500, ...]` starts with bytes
`28 23 00 00 94 11 00 00 ...`.

Payload constraints:

| Constraint | Value |
| --- | --- |
| Length `T` | `4 <= T <= 16384` bytes |
| Pulse count | `T / 4` integers, at most 4096 pulses |
| Alignment | `T` must be a multiple of 4 |
| Pulse values | Each duration must be greater than 0 |

### Header format

The header is a single 16-byte write.

| Offset | Size | Field | Encoding |
| --- | --- | --- | --- |
| 0 | 2 | Magic | `52 4D` (ASCII `RM`) |
| 2 | 1 | Protocol version | `01` |
| 3 | 1 | Command type | `00` = waveform |
| 4 | 2 | Chunk count `N` | `uint16`, number of chunk writes that follow |
| 6 | 2 | Chunk size `S` | `uint16`, byte length of a full chunk |
| 8 | 4 | Total size `T` | `uint32`, total payload bytes |
| 12 | 4 | Checksum | `uint32`, CRC-32 of the payload |

Header rules:

- `N >= 1`, `S >= 1`, and `S <= ATT_MTU - 3` (the negotiated maximum write
  payload).
- `T` satisfies the payload constraints above.
- `N` must equal `ceil(T / S)`.
- Chunks `0` through `N - 2` are exactly `S` bytes. The final chunk is
  `T - (N - 1) * S` bytes, which is between 1 and `S` inclusive.
- The client must not interleave writes for another transfer between the header
  and the final chunk.
- Reserved or unknown command types are rejected in version 1.

### Checksum

The checksum is CRC-32/ISO-HDLC (the standard IEEE 802.3 / zlib CRC-32),
computed over the `T` payload bytes only (the concatenated chunk bytes, in
order). It is not computed over the header.

Parameters: reflected polynomial `0xEDB88320`, initial value `0xFFFFFFFF`,
final XOR `0xFFFFFFFF`. The resulting 32-bit value is stored in the checksum
field in little-endian order.

### Chunk format

Each chunk write contains raw payload bytes only, with no chunk header. Chunk
`i` contains payload bytes `[i * S, min((i + 1) * S, T))`.

The client should use a chunk size that fits the negotiated ATT MTU (for
example, `ATT_MTU - 3`). Every chunk is sent as one ATT Write Request and must
be acknowledged before the next chunk is sent.

### Receiver behavior and errors

The device buffers a transfer until all `T` payload bytes have been received.
It validates the header, chunk boundaries, and checksum before transmitting.
A waveform is either transmitted in full or not at all; no partial waveform is
emitted.

On any error the device clears its reassembly state, returns to idle, and does
not transmit. Protocol version 1 has no application-level error response; the
ATT Write Response only confirms that a write was accepted at the ATT layer.
The client may retry an entire transfer starting from the header.

| Condition | Receiver action |
| --- | --- |
| Header has wrong magic, unsupported version, or unknown command type | Discard and return to idle |
| Header has invalid `N`, `S`, or `T`, or `N != ceil(T / S)` | Discard and return to idle |
| Header announces `S > ATT_MTU - 3` | Discard and return to idle |
| Chunk write has an unexpected length | Discard transfer and return to idle |
| Chunk write arrives while no transfer is active | Ignore and stay idle |
| Checksum does not match the received payload | Discard and return to idle |
| No write completes for 2 seconds during a transfer | Discard transfer and return to idle |
| A new valid header arrives before the current transfer completes | Discard the incomplete transfer and start the new one |

The client must consider a transfer failed if any write fails or times out, and
must resend the whole transfer (header plus chunks) to retry.

## Device info characteristic

The device info characteristic is a Read-only characteristic containing a
fixed 10-byte value. A single ATT Read returns the entire value.

| Offset | Size | Field | Encoding |
| --- | --- | --- | --- |
| 0 | 1 | Protocol version | `01` for protocol version 1 |
| 1 | 1 | Firmware major | `uint8` |
| 2 | 1 | Firmware minor | `uint8` |
| 3 | 1 | Firmware patch | `uint8` |
| 4 | 6 | Hardware MAC | 6 bytes, display order (for example, `AA:BB:CC:DD:EE:FF` is `AA BB CC DD EE FF`) |

The firmware version is the ESP32 application firmware version, not the
ESP-IDF version. The hardware MAC is the 6-byte base MAC address read from
eFuse, not a randomized or BLE-specific address.

Example value for protocol version 1, firmware `1.2.3`, and MAC
`AA:BB:CC:DD:EE:FF`:

```text
01 01 02 03 AA BB CC DD EE FF
```

Clients should read the device info characteristic after connecting to check
the protocol version and identify the device by its hardware MAC.

## IR receive characteristic

The IR receive characteristic reports waveforms captured by the device's IR
receiver. It is Notify-only; the client subscribes to its CCCD to receive
captures. If no client is subscribed, the device discards captured waveforms
and sends no notifications.

The notification transfer uses the same framing as the waveform command:

1. One 16-byte header notification, with the same layout and field encoding
   as the waveform command header (`type` `00` = waveform).
2. `N` chunk notifications in order, where `N` is the header chunk count.

Header fields use the values described in
[Header format](#header-format). Each chunk notification contains at most
`S = ATT_MTU - 3` raw payload bytes; the client reassembles the chunks in
order and verifies the CRC-32 from the header. Notifications are
unacknowledged at GATT, so the client must check the total payload size and
checksum to detect a lost or truncated transfer.

The payload has the same encoding as the waveform command payload: a
sequence of `uint32` little-endian pulse durations in microseconds,
alternating mark and space, starting with a mark. The total size is a
multiple of 4 bytes and at most 16384 bytes (4096 pulses). The device omits
the terminal idle interval that ends a capture; idle gaps between captured
segments are included as space durations.

The device uses an idle gap threshold of about 230 ms to delimit a capture.
Gaps shorter than that threshold stay inside one capture; a longer idle
period ends the capture and starts a new one.

## Worked example

Waveform with four pulses: `[9000, 4500, 560, 1690]`.

Payload bytes (`T = 16`, four `uint32` little-endian values):

```text
28 23 00 00 94 11 00 00 30 02 00 00 9A 06 00 00
```

CRC-32 of the payload is `0xD5AC66CE`, stored little-endian as
`CE 66 AC D5`.

Using chunk size `S = 8`, the transfer has `N = ceil(16 / 8) = 2` chunks.

Header write (16 bytes):

```text
52 4D 01 00 02 00 08 00 10 00 00 00 CE 66 AC D5
```

Chunk 0 write (8 bytes):

```text
28 23 00 00 94 11 00 00
```

Chunk 1 write (8 bytes):

```text
30 02 00 00 9A 06 00 00
```

The device verifies the CRC, then transmits 9000 µs mark, 4500 µs space,
560 µs mark, and 1690 µs space.
