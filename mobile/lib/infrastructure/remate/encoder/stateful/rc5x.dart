import '../../../../domain/models/remate/protocol_view.dart';
import '../utils/state_resolver.dart';

const supportedStates = <String>{};

List<int> encodeState(
  ProtocolView protocol,
  Map<String, Object?> rawTarget,
  Map<String, Object?>? previous,
) {
  prepareState(protocol, rawTarget, previous, supportedStates);
  return throw UnsupportedError(
    'RC5X pressToggle requires a device address and extended command code.',
  );
}
