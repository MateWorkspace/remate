import '../../models/schema/protocol.dart';
import '../../models/schema/protocol_state.dart';
import '../../models/schema/state.dart';
import '../utility/db.dart';
import 'pagination.dart';

abstract interface class ProtocolStateRepository {
  Future<ProtocolStateView> create(ProtocolState value, {Db? db});
  Future<ProtocolStateView?> read({
    required int protocolId,
    required int stateId,
    Db? db,
  });
  Future<ProtocolStateView> update(
    int protocolId,
    int stateId,
    ProtocolStateUpdate value, {
    Db? db,
  });
  Future<void> delete({required int protocolId, required int stateId, Db? db});
  Future<Page<ProtocolStateView>> list(
    PageRequest request, {
    int? protocolId,
    int? stateId,
    Db? db,
  });
}

final class ProtocolStateView {
  const ProtocolStateView({
    required this.protocolState,
    required this.protocol,
    required this.state,
  });

  final ProtocolState protocolState;
  final Protocol protocol;
  final State state;
}

final class ProtocolStateUpdate {
  const ProtocolStateUpdate({
    this.defaultValue,
    this.clearDefaultValue = false,
    this.currentValue,
    this.clearCurrentValue = false,
    this.minimum,
    this.clearMinimum = false,
    this.maximum,
    this.clearMaximum = false,
    this.step,
    this.clearStep = false,
    this.options,
    this.unit,
    this.clearUnit = false,
    this.note,
    this.clearNote = false,
  }) : assert(defaultValue == null || !clearDefaultValue),
       assert(currentValue == null || !clearCurrentValue),
       assert(minimum == null || !clearMinimum),
       assert(maximum == null || !clearMaximum),
       assert(step == null || !clearStep),
       assert(unit == null || !clearUnit),
       assert(note == null || !clearNote);

  final String? defaultValue;
  final bool clearDefaultValue;
  final String? currentValue;
  final bool clearCurrentValue;
  final double? minimum;
  final bool clearMinimum;
  final double? maximum;
  final bool clearMaximum;
  final double? step;
  final bool clearStep;
  final String? options;
  final String? unit;
  final bool clearUnit;
  final String? note;
  final bool clearNote;

  Map<String, Object?> toMap() => {
    'defaultValue': defaultValue,
    'clearDefaultValue': clearDefaultValue,
    'currentValue': currentValue,
    'clearCurrentValue': clearCurrentValue,
    'minimum': minimum,
    'clearMinimum': clearMinimum,
    'maximum': maximum,
    'clearMaximum': clearMaximum,
    'step': step,
    'clearStep': clearStep,
    'options': options,
    'unit': unit,
    'clearUnit': clearUnit,
    'note': note,
    'clearNote': clearNote,
  };
}
