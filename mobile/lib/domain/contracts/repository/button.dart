import '../../models/schema/button.dart';
import '../utility/db.dart';
import 'pagination.dart';

abstract interface class ButtonRepository {
  Future<Button> create(Button value, {Db? db});
  Future<Button?> read(int id, {Db? db});
  Future<Button?> readByCode(String code, {Db? db});
  Future<Button> update(int id, ButtonUpdate value, {Db? db});
  Future<void> delete(int id, {Db? db});
  Future<Page<Button>> list(PageRequest request, {Db? db});
  Future<Page<Button>> search(String query, PageRequest request, {Db? db});
}

final class ButtonUpdate {
  const ButtonUpdate({this.code, this.name});

  final String? code;
  final String? name;

  Map<String, Object?> toMap() => {'code': code, 'name': name};
}
