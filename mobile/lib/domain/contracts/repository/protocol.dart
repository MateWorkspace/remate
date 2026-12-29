import '../../models/remate/protocol_view.dart';
import '../../models/schema/protocol.dart';
import '../utility/db.dart';
import 'pagination.dart';

abstract interface class ProtocolRepository {
  Future<Protocol> create(Protocol value, {Db? db});
  Future<Protocol?> read(int id, {Db? db});
  Future<Protocol?> readByCode(String code, {Db? db});
  Future<ProtocolView?> readView(int id, {Db? db});
  Future<ProtocolView?> readViewByCode(String code, {Db? db});
  Future<Protocol> update(int id, ProtocolUpdate value, {Db? db});
  Future<void> delete(int id, {Db? db});
  Future<Page<Protocol>> list(PageRequest request, {Db? db});
  Future<Page<Protocol>> search(String query, PageRequest request, {Db? db});
}

final class ProtocolUpdate {
  const ProtocolUpdate({
    this.code,
    this.name,
    this.description,
    this.statefulness,
  });

  final String? code;
  final String? name;
  final String? description;
  final String? statefulness;

  Map<String, Object?> toMap() => {
    'code': code,
    'name': name,
    'description': description,
    'statefulness': statefulness,
  };
}
