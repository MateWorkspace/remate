import 'mitsubishi_heavy_common.dart';
import '../../../../domain/models/remate/protocol_view.dart';
import '../utils/state_resolver.dart';

const supportedStates = <String>{
  'power',
  'temperature',
  'mode',
  'fanSpeed',
  'verticalSwing',
  'horizontalSwing',
  'turbo',
  'econo',
  'threeDimensionalSwing',
  'clean',
  'silent',
  'night',
  'filter',
};

List<int> encodeState(
  ProtocolView protocol,
  Map<String, Object?> rawTarget,
  Map<String, Object?>? previous,
) {
  final target = prepareState(protocol, rawTarget, previous, supportedStates);
  return encodeMitsubishiHeavy(target, longFrame: true);
}
