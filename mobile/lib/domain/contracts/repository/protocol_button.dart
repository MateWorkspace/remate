import '../../models/schema/button.dart';
import '../../models/schema/protocol.dart';
import '../../models/schema/protocol_button.dart';
import '../utility/db.dart';
import 'pagination.dart';

abstract interface class ProtocolButtonRepository {
  Future<ProtocolButtonView> create(ProtocolButton value, {Db? db});
  Future<ProtocolButtonView?> read({
    required int protocolId,
    required int buttonId,
    Db? db,
  });
  Future<ProtocolButtonView> update(
    int protocolId,
    int buttonId,
    ProtocolButtonUpdate value, {
    Db? db,
  });
  Future<void> delete({required int protocolId, required int buttonId, Db? db});
  Future<Page<ProtocolButtonView>> list(
    PageRequest request, {
    int? protocolId,
    int? buttonId,
    Db? db,
  });
}

final class ProtocolButtonView {
  const ProtocolButtonView({
    required this.protocolButton,
    required this.protocol,
    required this.button,
  });

  final ProtocolButton protocolButton;
  final Protocol protocol;
  final Button button;
}

final class ProtocolButtonUpdate {
  const ProtocolButtonUpdate({this.note, this.clearNote = false})
    : assert(note == null || !clearNote);

  final String? note;
  final bool clearNote;

  Map<String, Object?> toMap() => {'note': note, 'clearNote': clearNote};
}
