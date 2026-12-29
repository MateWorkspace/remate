import 'package:sqflite/sqflite.dart';

import '../../../domain/contracts/utility/db.dart';
import 'sqlite_tx.dart';

final class SqliteDirectDb implements Db {
  const SqliteDirectDb(this._database);

  final Database _database;

  @override
  Future<List<Map<String, Object?>>> query(
    String sql, [
    List<Object?> parameters = const [],
  ]) => _database.rawQuery(sql, parameters);

  @override
  Future<int> execute(String sql, [List<Object?> parameters = const []]) =>
      _database.rawUpdate(sql, parameters);

  @override
  Future<T> tx<T>(Future<T> Function(Db tx) action) =>
      _database.transaction((transaction) => action(SqliteTxDb(transaction)));
}
