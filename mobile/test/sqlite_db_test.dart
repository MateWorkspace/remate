import 'package:flutter_test/flutter_test.dart';
import 'package:remate/domain/contracts/utility/db.dart';
import 'package:remate/infrastructure/utility/db/sqlite_direct.dart';
import 'package:remate/infrastructure/utility/db/sqlite_tx.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  late Database database;
  late Db db;

  setUp(() async {
    sqfliteFfiInit();
    database = await databaseFactoryFfi.openDatabase(inMemoryDatabasePath);
    db = SqliteDirectDb(database);
    await db.execute(
      'CREATE TABLE items (id INTEGER PRIMARY KEY, name TEXT NOT NULL)',
    );
  });

  tearDown(() => database.close());

  test(
    'direct execute returns affected counts and query binds parameters',
    () async {
      expect(
        await db.execute('INSERT INTO items (name) VALUES (?)', ['alpha']),
        1,
      );
      expect(
        await db.execute('INSERT INTO items (name) VALUES (?)', ['beta']),
        1,
      );

      expect(await db.query('SELECT id, name FROM items ORDER BY id'), [
        {'id': 1, 'name': 'alpha'},
        {'id': 2, 'name': 'beta'},
      ]);

      expect(
        await db.execute('UPDATE items SET name = ? WHERE name = ?', [
          'gamma',
          'beta',
        ]),
        1,
      );
      expect(
        await db.query('SELECT name FROM items WHERE name = ?', ['gamma']),
        [
          {'name': 'gamma'},
        ],
      );
    },
  );

  test('tx commits successful work and returns the callback result', () async {
    final result = await db.tx((tx) async {
      expect(tx, isA<SqliteTxDb>());
      await tx.execute('INSERT INTO items (name) VALUES (?)', ['committed']);
      expect(await tx.query('SELECT name FROM items'), [
        {'name': 'committed'},
      ]);
      return 'done';
    });

    expect(result, 'done');
    expect(await db.query('SELECT name FROM items'), [
      {'name': 'committed'},
    ]);
  });

  test('tx rolls back and rethrows when the callback fails', () async {
    await expectLater(
      db.tx((tx) async {
        await tx.execute('INSERT INTO items (name) VALUES (?)', [
          'rolled back',
        ]);
        throw StateError('failure');
      }),
      throwsStateError,
    );

    expect(await db.query('SELECT name FROM items'), isEmpty);
  });

  test('nested tx joins the outer transaction', () async {
    final result = await db.tx((tx) async {
      final innerResult = await tx.tx((innerTx) async {
        expect(innerTx, same(tx));
        await innerTx.execute('INSERT INTO items (name) VALUES (?)', ['inner']);
        return 42;
      });
      expect(await tx.query('SELECT name FROM items'), [
        {'name': 'inner'},
      ]);
      return innerResult;
    });

    expect(result, 42);
    expect(await db.query('SELECT name FROM items'), [
      {'name': 'inner'},
    ]);
  });
}
