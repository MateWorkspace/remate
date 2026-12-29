final class ProtocolState {
  const ProtocolState({
    required this.protocolId,
    required this.stateId,
    this.defaultValue,
    this.currentValue,
    this.minimum,
    this.maximum,
    this.step,
    this.options = '[]',
    this.unit,
    this.note,
  }) : assert(step == null || step > 0),
       assert(minimum == null || maximum == null || minimum <= maximum);

  factory ProtocolState.fromMap(Map<String, Object?> map) => ProtocolState(
    protocolId: map['protocol_id'] as int,
    stateId: map['state_id'] as int,
    defaultValue: map['default_value'] as String?,
    currentValue: map['current_value'] as String?,
    minimum: (map['minimum'] as num?)?.toDouble(),
    maximum: (map['maximum'] as num?)?.toDouble(),
    step: (map['step'] as num?)?.toDouble(),
    options: map['options'] as String,
    unit: map['unit'] as String?,
    note: map['note'] as String?,
  );

  final int protocolId;
  final int stateId;
  final String? defaultValue;
  final String? currentValue;
  final double? minimum;
  final double? maximum;
  final double? step;
  final String options;
  final String? unit;
  final String? note;

  Map<String, Object?> toMap() => {
    'protocol_id': protocolId,
    'state_id': stateId,
    'default_value': defaultValue,
    'current_value': currentValue,
    'minimum': minimum,
    'maximum': maximum,
    'step': step,
    'options': options,
    'unit': unit,
    'note': note,
  };
}
