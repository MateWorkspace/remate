import 'tcl112ac.dart' as tcl;
import '../../../../domain/models/remate/protocol_view.dart';
import '../utils/state_resolver.dart';

const supportedStates = <String>{
  'power',
  'temperature',
  'mode',
  'fanSpeed',
  'verticalSwing',
  'horizontalSwing',
  'econo',
  'health',
  'turbo',
  'light',
  'onTimer',
  'offTimer',
};

List<int> encodeState(
  ProtocolView protocol,
  Map<String, Object?> rawTarget,
  Map<String, Object?>? previous,
) {
  final target = prepareState(protocol, rawTarget, previous, supportedStates);
  return tcl.encodeTclState(target, previous, teknopoint: true);
}
