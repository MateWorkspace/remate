import 'haier_long.dart';
import '../../../../domain/models/remate/protocol_view.dart';
import '../utils/state_resolver.dart';

const supportedStates = <String>{
  ...haierLongStates,
  'clean',
  'auxiliaryHeating',
  'lightToggle',
};

List<int> encodeState(
  ProtocolView protocol,
  Map<String, Object?> rawTarget,
  Map<String, Object?>? previous,
) {
  final target = prepareState(protocol, rawTarget, previous, supportedStates);
  return encodeHaierLong(target, previous, bytes: 20);
}
