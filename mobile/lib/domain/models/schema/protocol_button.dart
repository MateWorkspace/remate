final class ProtocolButton {
  const ProtocolButton({
    required this.protocolId,
    required this.buttonId,
    this.note,
  });

  factory ProtocolButton.fromMap(Map<String, Object?> map) => ProtocolButton(
    protocolId: map['protocol_id'] as int,
    buttonId: map['button_id'] as int,
    note: map['note'] as String?,
  );

  final int protocolId;
  final int buttonId;
  final String? note;

  Map<String, Object?> toMap() => {
    'protocol_id': protocolId,
    'button_id': buttonId,
    'note': note,
  };
}
