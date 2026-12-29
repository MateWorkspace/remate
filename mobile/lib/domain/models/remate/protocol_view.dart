import '../schema/button.dart';
import '../schema/protocol.dart';
import '../schema/protocol_button.dart';
import '../schema/protocol_state.dart';
import '../schema/state.dart';

final class ProtocolView {
  const ProtocolView({
    required this.protocol,
    this.states = const [],
    this.buttons = const [],
  });

  final Protocol protocol;
  final List<ProtocolStateEntry> states;
  final List<ProtocolButtonEntry> buttons;
}

final class ProtocolStateEntry {
  const ProtocolStateEntry({required this.protocolState, required this.state});

  final ProtocolState protocolState;
  final State state;
}

final class ProtocolButtonEntry {
  const ProtocolButtonEntry({
    required this.protocolButton,
    required this.button,
  });

  final ProtocolButton protocolButton;
  final Button button;
}
