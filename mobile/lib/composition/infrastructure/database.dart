import 'package:sqflite/sqflite.dart' as sqflite;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../../domain/contracts/utility/db.dart';
import '../../infrastructure/utility/db/sqlite_direct.dart';

Future<Db> openAppDatabase() async {
  sqfliteFfiInit();
  final directory = await sqflite.databaseFactorySqflitePlugin
      .getDatabasesPath();
  final path = '$directory/remate.db';
  final database = await databaseFactoryFfi.openDatabase(path);
  return SqliteDirectDb(database);
}
