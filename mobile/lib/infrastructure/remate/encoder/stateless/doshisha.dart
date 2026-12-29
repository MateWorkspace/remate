import '../utils/pulse_writer.dart';

List<int> encodeButton(String button) {
  final data = switch (button) {
    'channel2LightLevel1' => 0x800B3048A5,
    'channel2LightOff' => 0x800B3048A1,
    'channel1LightOff' => 0x800B3048A0,
    'switchChannel' ||
    'timer60Minutes' ||
    'timer30Minutes' ||
    'lightOff' ||
    'lightLevelDown' ||
    'lightLevelUp' ||
    'lightLevel1' ||
    'lightLevel2' ||
    'lightLevel3' ||
    'lightLevel4' ||
    'lightOn' ||
    'nightLight' => throw UnsupportedError(
      'DOSHISHA "$button" requires the RC-Z01 channel (1 or 2).',
    ),
    _ => throw UnsupportedError(
      'DOSHISHA has no documented waveform for "$button".',
    ),
  };
  final writer = PulseWriter()
    ..mark(3412)
    ..space(1722)
    ..bits(
      data,
      40,
      oneMark: 420,
      oneSpace: 1310,
      zeroMark: 420,
      zeroSpace: 452,
    )
    ..mark(420)
    ..space(100000);
  return writer.finish();
}
