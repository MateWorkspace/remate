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
    'ARRIS press/release needs a command number; the seeds provide only buttonReleased.',
  );
}
