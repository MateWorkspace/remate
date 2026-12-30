import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/composition/infrastructure/ble.dart';

void main() {
  test('waveform transfer matches the protocol document example', () {
    final transfer = buildWaveformTransfer([
      9000,
      4500,
      560,
      1690,
    ], maxWritePayload: 20);

    expect(transfer.header, [
      0x52,
      0x4D,
      0x01,
      0x00,
      0x01,
      0x00,
      0x14,
      0x00,
      0x10,
      0x00,
      0x00,
      0x00,
      0xCE,
      0x66,
      0xAC,
      0xD5,
    ]);
    expect(transfer.chunks, [
      [
        0x28,
        0x23,
        0x00,
        0x00,
        0x94,
        0x11,
        0x00,
        0x00,
        0x30,
        0x02,
        0x00,
        0x00,
        0x9A,
        0x06,
        0x00,
        0x00,
      ],
    ]);
  });

  test('waveform transfer splits payload across chunks', () {
    final transfer = buildWaveformTransfer([
      1,
      2,
      3,
      4,
      5,
      6,
    ], maxWritePayload: 20);
    expect(transfer.header[4], 2);
    expect(transfer.header[5], 0);
    expect(transfer.header[6], 20);
    expect(transfer.header[7], 0);
    expect(transfer.header[8], 24);
    expect(transfer.chunks.map((chunk) => chunk.length), [20, 4]);
  });

  test('crc32 matches the zlib IEEE check value', () {
    expect(crc32('123456789'.codeUnits), 0xCBF43926);
  });

  test('device details are parsed from the 10-byte payload', () {
    final details = parseDeviceDetails([
      0x01,
      0x01,
      0x02,
      0x03,
      0xAA,
      0xBB,
      0xCC,
      0xDD,
      0xEE,
      0xFF,
    ]);
    expect(details.protocolVersion, 1);
    expect(details.firmwareVersion, '1.2.3');
    expect(details.hardwareMac, 'AA:BB:CC:DD:EE:FF');

    expect(() => parseDeviceDetails([1, 2, 3]), throwsStateError);
  });
}
