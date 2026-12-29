import '../../models/remate/protocol_view.dart';

abstract interface class Encoder {
  List<int> encodeStateless(ProtocolView protocol, String button);
  List<int> encodeStateful(
    ProtocolView protocol,
    Map<String, Object?> targetState, [
    Map<String, Object?>? previousState,
  ]);
}
