import 'package:sqflite/sqflite.dart';

import '../../domain/contracts/utility/db.dart';
import '../../infrastructure/utility/db/sqlite_direct.dart';

Future<Db> openAppDatabase() async {
  final path = '${await getDatabasesPath()}/remate.db';
  final database = await openDatabase(path);
  return SqliteDirectDb(database);
}
