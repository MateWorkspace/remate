import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/domain/contracts/repository/brand.dart';
import 'package:mobile/domain/contracts/repository/button.dart';
import 'package:mobile/domain/contracts/repository/family.dart';
import 'package:mobile/domain/contracts/repository/migration.dart';
import 'package:mobile/domain/contracts/repository/pagination.dart';
import 'package:mobile/domain/contracts/repository/protocol.dart';
import 'package:mobile/domain/contracts/repository/protocol_button.dart';
import 'package:mobile/domain/contracts/repository/protocol_state.dart';
import 'package:mobile/domain/contracts/repository/state.dart';
import 'package:mobile/domain/contracts/utility/db.dart';
import 'package:mobile/domain/contracts/utility/logger.dart';
import 'package:mobile/domain/models/schema/brand.dart';
import 'package:mobile/domain/models/schema/brand_family_protocol.dart';
import 'package:mobile/domain/models/schema/button.dart' as button_model;
import 'package:mobile/domain/models/schema/family.dart';
import 'package:mobile/domain/models/schema/migration.dart';
import 'package:mobile/domain/models/schema/protocol.dart';
import 'package:mobile/domain/models/schema/protocol_button.dart';
import 'package:mobile/domain/models/schema/protocol_state.dart';
import 'package:mobile/domain/models/schema/state.dart' as state_model;
import 'package:mobile/infrastructure/repository/brand/sqlite.dart';
import 'package:mobile/infrastructure/repository/brand_family_protocol/sqlite.dart';
import 'package:mobile/infrastructure/repository/button/sqlite.dart';
import 'package:mobile/infrastructure/repository/family/sqlite.dart';
import 'package:mobile/infrastructure/repository/migration/sqlite.dart';
import 'package:mobile/infrastructure/repository/protocol/sqlite.dart';
import 'package:mobile/infrastructure/repository/protocol_button/sqlite.dart';
import 'package:mobile/infrastructure/repository/protocol_state/sqlite.dart';
import 'package:mobile/infrastructure/repository/state/sqlite.dart';
import 'package:mobile/infrastructure/utility/db/sqlite_direct.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  late Database database;
  late Db db;
  late _RecordingLogger logger;
  late SqliteBrandRepository brandRepository;
  late SqliteFamilyRepository familyRepository;
  late SqliteStateRepository stateRepository;
  late SqliteButtonRepository buttonRepository;
  late SqliteProtocolRepository protocolRepository;
  late SqliteProtocolStateRepository protocolStateRepository;
  late SqliteProtocolButtonRepository protocolButtonRepository;
  late SqliteBrandFamilyProtocolRepository brandFamilyProtocolRepository;
  late SqliteMigrationRepository migrationRepository;

  setUpAll(() {
    sqfliteFfiInit();
  });

  setUp(() async {
    database = await databaseFactoryFfi.openDatabase(inMemoryDatabasePath);
    db = SqliteDirectDb(database);
    await _createSchema(db);
    logger = _RecordingLogger();
    brandRepository = SqliteBrandRepository(db, logger);
    familyRepository = SqliteFamilyRepository(db, logger);
    stateRepository = SqliteStateRepository(db, logger);
    buttonRepository = SqliteButtonRepository(db, logger);
    protocolRepository = SqliteProtocolRepository(db, logger);
    protocolStateRepository = SqliteProtocolStateRepository(db, logger);
    protocolButtonRepository = SqliteProtocolButtonRepository(db, logger);
    brandFamilyProtocolRepository = SqliteBrandFamilyProtocolRepository(
      db,
      logger,
    );
    migrationRepository = SqliteMigrationRepository(db, logger);
  });

  tearDown(() => database.close());

  test('brand repository supports CRUD, pagination, and search', () async {
    await brandRepository.create(
      const Brand(id: 1, slug: 'samsung', name: 'Samsung'),
    );
    await brandRepository.create(
      const Brand(id: 2, slug: 'daikin', name: 'Daikin'),
    );
    await brandRepository.create(const Brand(id: 3, slug: 'aeg', name: 'AEG'));

    expect((await brandRepository.read(1))?.name, 'Samsung');
    expect((await brandRepository.readBySlug('daikin'))?.id, 2);

    final firstPage = await brandRepository.list(
      const PageRequest(page: 1, pageSize: 2),
    );
    expect(firstPage.items.map((brand) => brand.id), [1, 2]);
    expect(firstPage.total, 3);
    expect(firstPage.hasNext, isTrue);

    final secondPage = await brandRepository.list(
      const PageRequest(page: 2, pageSize: 2),
    );
    expect(secondPage.items.map((brand) => brand.id), [3]);
    expect(secondPage.total, 3);
    expect(secondPage.hasNext, isFalse);

    final longSearch = await brandRepository.search(
      'ung',
      const PageRequest(pageSize: 10),
    );
    expect(longSearch.items.map((brand) => brand.id), [1]);
    expect(longSearch.total, 1);

    final shortSearch = await brandRepository.search(
      'Sa',
      const PageRequest(pageSize: 10),
    );
    expect(shortSearch.items.map((brand) => brand.id), [1]);

    final escapedSearch = await brandRepository.search(
      '%',
      const PageRequest(pageSize: 10),
    );
    expect(escapedSearch.items, isEmpty);

    final updatedBrand = await brandRepository.update(
      1,
      const BrandUpdate(name: 'Samsung Electronics'),
    );
    expect(updatedBrand.name, 'Samsung Electronics');
    expect(updatedBrand.slug, 'samsung');
    expect((await brandRepository.read(1))?.name, 'Samsung Electronics');

    final unchangedBrand = await brandRepository.update(1, const BrandUpdate());
    expect(unchangedBrand.name, 'Samsung Electronics');

    await brandRepository.delete(3);
    expect(await brandRepository.read(3), isNull);
    expect(logger.warnings, isEmpty);
  });

  test('regular repositories map all schema fields', () async {
    await familyRepository.create(
      const Family(id: 1, slug: 'air_conditioner', name: 'Air conditioner'),
    );
    await stateRepository.create(
      const state_model.State(
        id: 1,
        code: 'temperature',
        name: 'Temperature',
        type: 'number',
      ),
    );
    await buttonRepository.create(
      const button_model.Button(
        id: 1,
        code: 'powerToggle',
        name: 'Power Toggle',
      ),
    );
    await protocolRepository.create(
      const Protocol(
        id: 1,
        code: 'SAMSUNG_AC',
        name: 'Samsung A/C',
        description: 'Samsung protocol',
        statefulness: 'stateful',
      ),
    );

    expect((await familyRepository.readBySlug('air_conditioner'))?.id, 1);
    expect((await stateRepository.readByCode('temperature'))?.type, 'number');
    expect(
      (await buttonRepository.readByCode('powerToggle'))?.name,
      'Power Toggle',
    );
    expect(
      (await protocolRepository.readByCode('SAMSUNG_AC'))?.statefulness,
      'stateful',
    );
    expect(
      (await familyRepository.search('ondi', const PageRequest())).total,
      1,
    );
    expect(
      (await stateRepository.search('perat', const PageRequest())).total,
      1,
    );
    expect(
      (await buttonRepository.search('Toggl', const PageRequest())).total,
      1,
    );
    expect(
      (await protocolRepository.search('Samsu', const PageRequest())).total,
      1,
    );

    final updatedFamily = await familyRepository.update(
      1,
      const FamilyUpdate(name: 'Air conditioner unit'),
    );
    expect(updatedFamily.slug, 'air_conditioner');
    expect(updatedFamily.name, 'Air conditioner unit');

    final updatedState = await stateRepository.update(
      1,
      const StateUpdate(name: 'Target temperature'),
    );
    expect(updatedState.code, 'temperature');
    expect(updatedState.type, 'number');
    expect(updatedState.name, 'Target temperature');

    final updatedButton = await buttonRepository.update(
      1,
      const ButtonUpdate(name: 'Power'),
    );
    expect(updatedButton.code, 'powerToggle');
    expect(updatedButton.name, 'Power');

    final updatedProtocol = await protocolRepository.update(
      1,
      const ProtocolUpdate(description: 'Updated description'),
    );
    expect(updatedProtocol.code, 'SAMSUNG_AC');
    expect(updatedProtocol.statefulness, 'stateful');
    expect(updatedProtocol.description, 'Updated description');
  });

  test(
    'pivot repositories return hydrated views and support filters',
    () async {
      await _seedPivotDependencies(
        brandRepository: brandRepository,
        familyRepository: familyRepository,
        stateRepository: stateRepository,
        buttonRepository: buttonRepository,
        protocolRepository: protocolRepository,
      );

      final protocolState = await protocolStateRepository.create(
        const ProtocolState(
          protocolId: 1,
          stateId: 1,
          defaultValue: '"16"',
          currentValue: '"18"',
          minimum: 16,
          maximum: 30,
          step: 1,
          options: '[16, 17]',
          unit: '°C',
          note: 'temperature note',
        ),
      );
      expect(protocolState.protocol.code, 'SAMSUNG_AC');
      expect(protocolState.state.code, 'temperature');
      expect(protocolState.protocolState.maximum, 30);
      expect(protocolState.protocolState.currentValue, '"18"');

      final updatedState = await protocolStateRepository.update(
        1,
        1,
        const ProtocolStateUpdate(currentValue: '"19"', note: 'updated'),
      );
      expect(updatedState.protocolState.note, 'updated');
      expect(updatedState.protocolState.currentValue, '"19"');
      expect(updatedState.protocolState.defaultValue, '"16"');
      expect(updatedState.protocolState.minimum, 16);
      expect(updatedState.protocolState.maximum, 30);
      expect(updatedState.protocolState.options, '[16, 17]');

      final clearedState = await protocolStateRepository.update(
        1,
        1,
        const ProtocolStateUpdate(
          clearCurrentValue: true,
          clearNote: true,
          clearUnit: true,
        ),
      );
      expect(clearedState.protocolState.currentValue, isNull);
      expect(clearedState.protocolState.note, isNull);
      expect(clearedState.protocolState.unit, isNull);
      expect(clearedState.protocolState.defaultValue, '"16"');

      final unchangedState = await protocolStateRepository.update(
        1,
        1,
        const ProtocolStateUpdate(),
      );
      expect(unchangedState.protocolState.defaultValue, '"16"');

      expect(
        () => ProtocolStateUpdate(note: 'x', clearNote: true),
        throwsA(isA<AssertionError>()),
      );
      expect(
        (await protocolStateRepository.list(
          const PageRequest(),
          protocolId: 1,
        )).items,
        hasLength(1),
      );

      final protocolButton = await protocolButtonRepository.create(
        const ProtocolButton(protocolId: 1, buttonId: 1, note: 'first'),
      );
      expect(protocolButton.protocol.code, 'SAMSUNG_AC');
      expect(protocolButton.button.code, 'powerToggle');
      expect(
        (await protocolButtonRepository.update(
          1,
          1,
          const ProtocolButtonUpdate(note: 'updated'),
        )).protocolButton.note,
        'updated',
      );
      final clearedButton = await protocolButtonRepository.update(
        1,
        1,
        const ProtocolButtonUpdate(clearNote: true),
      );
      expect(clearedButton.protocolButton.note, isNull);
      expect(
        (await protocolButtonRepository.list(
          const PageRequest(),
          buttonId: 1,
        )).total,
        1,
      );

      final brandFamily = await brandFamilyProtocolRepository.create(
        const BrandFamilyProtocol(brandId: 1, familyId: 1, protocolId: 1),
      );
      expect(brandFamily.brand.slug, 'samsung');
      expect(brandFamily.family.slug, 'air_conditioner');
      expect(brandFamily.protocol.code, 'SAMSUNG_AC');
      expect(
        (await brandFamilyProtocolRepository.list(
          const PageRequest(),
          familyId: 1,
        )).total,
        1,
      );

      await protocolStateRepository.delete(protocolId: 1, stateId: 1);
      await protocolButtonRepository.delete(protocolId: 1, buttonId: 1);
      await brandFamilyProtocolRepository.delete(
        brandId: 1,
        familyId: 1,
        protocolId: 1,
      );
      expect(
        await protocolStateRepository.read(protocolId: 1, stateId: 1),
        isNull,
      );
      expect(
        await protocolButtonRepository.read(protocolId: 1, buttonId: 1),
        isNull,
      );
      expect(
        await brandFamilyProtocolRepository.read(
          brandId: 1,
          familyId: 1,
          protocolId: 1,
        ),
        isNull,
      );
    },
  );

  test(
    'protocol repository returns full stateful and stateless views',
    () async {
      await stateRepository.create(
        const state_model.State(
          id: 1,
          code: 'temperature',
          name: 'Temperature',
          type: 'number',
        ),
      );
      await stateRepository.create(
        const state_model.State(
          id: 2,
          code: 'power',
          name: 'Power',
          type: 'boolean',
        ),
      );
      await buttonRepository.create(
        const button_model.Button(
          id: 1,
          code: 'powerToggle',
          name: 'Power Toggle',
        ),
      );
      await buttonRepository.create(
        const button_model.Button(id: 2, code: 'mute', name: 'Mute'),
      );
      await protocolRepository.create(
        const Protocol(
          id: 1,
          code: 'SAMSUNG_AC',
          name: 'Samsung A/C',
          description: 'Stateful protocol',
          statefulness: 'stateful',
        ),
      );
      await protocolRepository.create(
        const Protocol(
          id: 2,
          code: 'NEC',
          name: 'NEC',
          description: 'Stateless protocol',
          statefulness: 'stateless',
        ),
      );
      await protocolStateRepository.create(
        const ProtocolState(
          protocolId: 1,
          stateId: 1,
          currentValue: '"20"',
          minimum: 16,
          maximum: 30,
          step: 1,
        ),
      );
      await protocolStateRepository.create(
        const ProtocolState(protocolId: 1, stateId: 2),
      );
      await protocolButtonRepository.create(
        const ProtocolButton(protocolId: 1, buttonId: 2, note: 'ignored'),
      );
      await protocolButtonRepository.create(
        const ProtocolButton(protocolId: 2, buttonId: 1, note: 'tv power'),
      );
      await protocolButtonRepository.create(
        const ProtocolButton(protocolId: 2, buttonId: 2),
      );

      final stateful = await protocolRepository.readView(1);
      expect(stateful, isNotNull);
      expect(stateful!.protocol.code, 'SAMSUNG_AC');
      expect(stateful.states.map((entry) => entry.state.code), [
        'temperature',
        'power',
      ]);
      expect(stateful.states.first.state.type, 'number');
      expect(stateful.states.first.protocolState.currentValue, '"20"');
      expect(stateful.states.first.protocolState.maximum, 30);
      expect(stateful.buttons, isEmpty);

      final stateless = await protocolRepository.readViewByCode('NEC');
      expect(stateless, isNotNull);
      expect(stateless!.protocol.code, 'NEC');
      expect(stateless.buttons.map((entry) => entry.button.code), [
        'powerToggle',
        'mute',
      ]);
      expect(stateless.buttons.first.protocolButton.note, 'tv power');
      expect(stateless.states, isEmpty);

      final inTransaction = await db.tx(
        (tx) => protocolRepository.readView(1, db: tx),
      );
      expect(inTransaction?.states, hasLength(2));

      expect(await protocolRepository.readView(999), isNull);
      expect(await protocolRepository.readViewByCode('MISSING'), isNull);
    },
  );

  test('migration repository keeps a single idempotent row', () async {
    expect(await migrationRepository.read(), isNull);

    final created = await migrationRepository.idempotentCreate(
      const Migration(
        version: 1,
        name: 'initial',
        appliedAt: '2026-01-01T00:00:00.000Z',
      ),
    );
    expect(created.version, 1);

    final repeated = await migrationRepository.idempotentCreate(
      const Migration(
        version: 2,
        name: 'ignored',
        appliedAt: '2026-02-01T00:00:00.000Z',
      ),
    );
    expect(repeated.version, 1);
    expect(repeated.name, 'initial');

    final updated = await migrationRepository.update(
      const MigrationUpdate(version: 2, name: 'updated'),
    );
    expect(updated.version, 2);
    expect(updated.name, 'updated');
    expect(updated.appliedAt, '2026-01-01T00:00:00.000Z');
    expect((await migrationRepository.read())?.name, 'updated');

    final unchanged = await migrationRepository.update(const MigrationUpdate());
    expect(unchanged.version, 2);
    expect(unchanged.name, 'updated');
    expect(
      (await db.query('SELECT COUNT(*) AS total FROM migrations'))
          .first['total'],
      1,
    );
  });

  test('optional transaction db participates in caller transaction', () async {
    await expectLater(
      db.tx((tx) async {
        await brandRepository.create(
          const Brand(id: 1, slug: 'transient', name: 'Transient'),
          db: tx,
        );
        expect((await brandRepository.read(1, db: tx))?.slug, 'transient');
        throw StateError('rollback');
      }),
      throwsStateError,
    );
    expect(await brandRepository.read(1), isNull);
  });

  test('errors and warnings are logged through the logger contract', () async {
    await brandRepository.create(
      const Brand(id: 1, slug: 'samsung', name: 'Samsung'),
    );

    await expectLater(
      brandRepository.create(
        const Brand(id: 2, slug: 'samsung', name: 'Duplicate'),
      ),
      throwsA(anything),
    );
    expect(logger.errors, hasLength(1));
    expect(logger.errors.first.tag, 'SqliteBrandRepository/create');

    await brandRepository.delete(999);
    expect(logger.warnings, hasLength(1));
  });
}

Future<void> _seedPivotDependencies({
  required SqliteBrandRepository brandRepository,
  required SqliteFamilyRepository familyRepository,
  required SqliteStateRepository stateRepository,
  required SqliteButtonRepository buttonRepository,
  required SqliteProtocolRepository protocolRepository,
}) async {
  await brandRepository.create(
    const Brand(id: 1, slug: 'samsung', name: 'Samsung'),
  );
  await familyRepository.create(
    const Family(id: 1, slug: 'air_conditioner', name: 'Air conditioner'),
  );
  await stateRepository.create(
    const state_model.State(
      id: 1,
      code: 'temperature',
      name: 'Temperature',
      type: 'number',
    ),
  );
  await buttonRepository.create(
    const button_model.Button(id: 1, code: 'powerToggle', name: 'Power Toggle'),
  );
  await protocolRepository.create(
    const Protocol(
      id: 1,
      code: 'SAMSUNG_AC',
      name: 'Samsung A/C',
      description: 'Samsung protocol',
      statefulness: 'stateful',
    ),
  );
}

Future<void> _createSchema(Db db) async {
  await db.execute('''
CREATE TABLE migrations (
  version    INTEGER PRIMARY KEY NOT NULL CHECK (version > 0),
  name       TEXT    NOT NULL,
  applied_at TEXT    NOT NULL DEFAULT CURRENT_TIMESTAMP
)
''');
  await db.execute('''
CREATE TABLE brands (
  id   INTEGER PRIMARY KEY NOT NULL,
  slug TEXT    NOT NULL UNIQUE,
  name TEXT    NOT NULL
)
''');
  await db.execute('''
CREATE TABLE families (
  id   INTEGER PRIMARY KEY NOT NULL,
  slug TEXT    NOT NULL UNIQUE,
  name TEXT    NOT NULL
)
''');
  await db.execute('''
CREATE TABLE states (
  id   INTEGER PRIMARY KEY NOT NULL,
  code TEXT    NOT NULL UNIQUE,
  name TEXT    NOT NULL,
  type TEXT    NOT NULL CHECK (type IN ('boolean', 'number', 'options'))
)
''');
  await db.execute('''
CREATE TABLE buttons (
  id   INTEGER PRIMARY KEY NOT NULL,
  code TEXT    NOT NULL UNIQUE,
  name TEXT    NOT NULL
)
''');
  await db.execute('''
CREATE TABLE protocols (
  id           INTEGER PRIMARY KEY NOT NULL,
  code         TEXT    NOT NULL UNIQUE,
  name         TEXT    NOT NULL,
  description  TEXT    NOT NULL,
  statefulness TEXT    NOT NULL CHECK (statefulness IN ('stateful', 'stateless'))
)
''');
  await db.execute('''
CREATE TABLE protocol_state (
  protocol_id   INTEGER NOT NULL REFERENCES protocols (id),
  state_id      INTEGER NOT NULL REFERENCES states (id),
  default_value TEXT,
  current_value TEXT DEFAULT NULL,
  minimum       REAL,
  maximum       REAL,
  step          REAL,
  options       TEXT    NOT NULL DEFAULT '[]',
  unit          TEXT,
  note          TEXT,
  PRIMARY KEY (protocol_id, state_id)
)
''');
  await db.execute('''
CREATE TABLE protocol_button (
  protocol_id INTEGER NOT NULL REFERENCES protocols (id),
  button_id   INTEGER NOT NULL REFERENCES buttons (id),
  note        TEXT,
  PRIMARY KEY (protocol_id, button_id)
)
''');
  await db.execute('''
CREATE TABLE brand_family_protocols (
  brand_id    INTEGER NOT NULL REFERENCES brands (id),
  family_id   INTEGER NOT NULL REFERENCES families (id),
  protocol_id INTEGER NOT NULL REFERENCES protocols (id),
  PRIMARY KEY (brand_id, family_id, protocol_id)
)
''');

  for (final table in [
    'brands',
    'families',
    'states',
    'buttons',
    'protocols',
  ]) {
    await db.execute(
      "CREATE VIRTUAL TABLE ${table}_name_search USING fts5("
      "name, content='$table', content_rowid='id', tokenize='trigram')",
    );
    await db.execute('''
CREATE TRIGGER ${table}_name_search_ai AFTER INSERT ON $table BEGIN
  INSERT INTO ${table}_name_search(rowid, name) VALUES (new.id, new.name);
END
''');
    await db.execute('''
CREATE TRIGGER ${table}_name_search_ad AFTER DELETE ON $table BEGIN
  INSERT INTO ${table}_name_search(${table}_name_search, rowid, name)
  VALUES ('delete', old.id, old.name);
END
''');
    await db.execute('''
CREATE TRIGGER ${table}_name_search_au AFTER UPDATE OF name ON $table BEGIN
  INSERT INTO ${table}_name_search(${table}_name_search, rowid, name)
  VALUES ('delete', old.id, old.name);
  INSERT INTO ${table}_name_search(rowid, name) VALUES (new.id, new.name);
END
''');
  }
}

final class _RecordingLogger implements Logger {
  final errors = <({String tag, String message, Map<String, Object?>? meta})>[];
  final warnings =
      <({String tag, String message, Map<String, Object?>? meta})>[];

  @override
  void error(String tag, String message, {Map<String, Object?>? meta}) {
    errors.add((tag: tag, message: message, meta: meta));
  }

  @override
  void warn(String tag, String message, {Map<String, Object?>? meta}) {
    warnings.add((tag: tag, message: message, meta: meta));
  }

  @override
  void info(String tag, String message, {Map<String, Object?>? meta}) {}

  @override
  void debug(String tag, String message, {Map<String, Object?>? meta}) {}
}
