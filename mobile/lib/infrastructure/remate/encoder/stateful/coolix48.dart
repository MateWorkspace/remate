import 'coolix.dart' as coolix;
import '../../../../domain/models/remate/protocol_view.dart';
import '../utils/state_resolver.dart';

const supportedStates = <String>{
  'power',
  'mode',
  'temperature',
  'fanSpeed',
  'zoneFollow',
  'sensorTemperature',
  'temperatureUnit',
};

const _low = [12, 2, 10, 6, 14, 1, 9, 5, 13, 3, 11, 7, 15];
const _high = [0, 8, 4, 12, 2, 10, 6, 14, 1, 9, 5];

List<int> encodeState(
  ProtocolView protocol,
  Map<String, Object?> rawTarget,
  Map<String, Object?>? previous,
) {
  final target = prepareState(
    protocol,
    rawTarget,
    previous,
    supportedStates,
    usePrevious: coolix.usePrevious,
  );
  final unit = target['temperatureUnit'];
  if (unit == 'celsius') {
    throw UnsupportedError(
      'COOLIX48 needs native Fahrenheit; Celsius uses COOLIX',
    );
  }
  if (unit != 'fahrenheit') throw ArgumentError.value(unit, 'temperatureUnit');

  final celsius = target['temperature'];
  if (celsius is! int || celsius < 17 || celsius > 30) {
    throw ArgumentError.value(celsius, 'temperature', 'Expected 17-30 Celsius');
  }
  final power = target['power'];
  if (power is! bool) throw ArgumentError.value(power, 'power');
  // The catalog keeps setpoints in Celsius. This signal uses integer Fahrenheit.
  final temperature = (celsius * 9 / 5 + 32).round();
  final lowRange = temperature <= 75;
  final code = lowRange ? _low[temperature - 63] : _high[temperature - 76];
  return coolix.coolixPulses(
    power ? coolix.coolixSettings(target, code) : 0xb27be0,
    fahrenheitRange: lowRange ? 1 : 3,
  );
}
