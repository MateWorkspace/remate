import '../../models/schema/state.dart';
import '../utility/db.dart';
import 'pagination.dart';

abstract interface class StateRepository {
  Future<State> create(State value, {Db? db});
  Future<State?> read(int id, {Db? db});
  Future<State?> readByCode(String code, {Db? db});
  Future<State> update(int id, StateUpdate value, {Db? db});
  Future<void> delete(int id, {Db? db});
  Future<Page<State>> list(PageRequest request, {Db? db});
  Future<Page<State>> search(String query, PageRequest request, {Db? db});
}

final class StateUpdate {
  const StateUpdate({this.code, this.name, this.type});

  final String? code;
  final String? name;
  final String? type;

  Map<String, Object?> toMap() => {'code': code, 'name': name, 'type': type};
}
