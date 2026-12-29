import 'package:sqflite/sqflite.dart';

import '../../../domain/contracts/utility/db.dart';

final class SqliteTxDb implements Db {
  const SqliteTxDb(this._transaction);

  final Transaction _transaction;

  @override
  Future<List<Map<String, Object?>>> query(
    String sql, [
    List<Object?> parameters = const [],
  ]) => _transaction.rawQuery(sql, parameters);

  @override
  Future<int> execute(String sql, [List<Object?> parameters = const []]) =>
      _transaction.rawUpdate(sql, parameters);

  @override
  Future<T> tx<T>(Future<T> Function(Db tx) action) => action(this);
}
