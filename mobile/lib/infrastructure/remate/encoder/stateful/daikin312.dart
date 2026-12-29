import 'daikin2.dart' as daikin2;
import '../../../../domain/models/remate/protocol_view.dart';
import '../utils/state_resolver.dart';

const supportedStates = daikin2.supportedStates;

List<int> encodeState(
  ProtocolView protocol,
  Map<String, Object?> rawTarget,
  Map<String, Object?>? previous,
) {
  final target = prepareState(protocol, rawTarget, previous, supportedStates);
  return daikin2.encodeDaikinExtended(target, extendedTemperature: true);
}
