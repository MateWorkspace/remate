import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:remate/domain/contracts/utility/db.dart';
import 'package:remate/domain/contracts/utility/logger.dart';
import 'package:remate/domain/models/logger/meta.dart';
import 'package:remate/domain/models/remate/protocol_view.dart';
import 'package:remate/domain/models/schema/protocol.dart';
import 'package:remate/infrastructure/remate/encoder/mapper.dart';
import 'package:remate/infrastructure/remate/encoder/utils/pulse_writer.dart';
import 'package:remate/infrastructure/remate/encoder/stateful/_index.dart'
    as stateful;
import 'package:remate/infrastructure/remate/encoder/stateless/_index.dart'
    as stateless;
import 'package:remate/infrastructure/repository/protocol/sqlite.dart';
import 'package:remate/infrastructure/utility/db/sqlite_direct.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  late Database database;
  late Db db;
  late SqliteProtocolRepository protocolRepository;

  setUpAll(() async {
    sqfliteFfiInit();
    database = await databaseFactoryFfi.openDatabase(inMemoryDatabasePath);
    db = SqliteDirectDb(database);
    await _applyMigrations(database);
    protocolRepository = SqliteProtocolRepository(db, _RecordingLogger());
  });

  tearDownAll(() => database.close());

  test('JVC VCR Power On matches the reference waveform', () async {
    final encoder = EncoderMapper(_RecordingLogger());
    final protocol = await _loadView(protocolRepository, 'JVC');
    final expected = <int>[
      8400,
      4200,
      for (final bit in '1100001010111000'.split('')) ...[
        525,
        bit == '1' ? 1725 : 525,
      ],
      525,
      21675,
    ];
    expect(encoder.encodeStateless(protocol, 'powerOn'), expected);
  });

  test('encoder logs and rethrows an error once', () async {
    final logger = _RecordingLogger();
    final encoder = EncoderMapper(logger);
    final jvc = await _loadView(protocolRepository, 'JVC');
    final missing = ProtocolView(
      protocol: const Protocol(
        id: 999,
        code: 'missing',
        name: 'Missing',
        description: '',
        statefulness: 'stateless',
      ),
      buttons: jvc.buttons,
    );

    expect(
      () => encoder.encodeStateless(missing, 'powerOn'),
      throwsArgumentError,
    );
    expect(logger.errors.single.$1, 'EncoderMapper/encodeStateless');
    expect(logger.errors.single.$2, containsPair('protocol', 'missing'));
  });

  test('an ambiguous documented button does not emit a waveform', () async {
    final logger = _RecordingLogger();
    final encoder = EncoderMapper(logger);
    final nec = await _loadView(protocolRepository, 'NEC');

    expect(
      () => encoder.encodeStateless(nec, 'powerOn'),
      throwsUnsupportedError,
    );
    expect(logger.errors.single.$2, containsPair('button', 'powerOn'));
  });

  test('protocol view validation rejects undocumented controls', () async {
    final encoder = EncoderMapper(_RecordingLogger());
    final jvc = await _loadView(protocolRepository, 'JVC');
    final rhoss = await _loadView(protocolRepository, 'RHOSS');

    expect(
      () => encoder.encodeStateless(jvc, 'missingButton'),
      throwsArgumentError,
    );
    expect(
      () => encoder.encodeStateful(rhoss, {'missingState': true}),
      throwsArgumentError,
    );
    expect(
      () => encoder.encodeStateful(rhoss, {'temperature': 999}),
      throwsArgumentError,
    );
    final coolix48 = await _loadView(protocolRepository, 'COOLIX48');
    expect(
      () => encoder.encodeStateful(coolix48, {'clean': true}, {'clean': false}),
      throwsUnsupportedError,
    );
  });

  test('pulse writer merges neighboring pulses of the same level', () {
    final writer = PulseWriter()
      ..mark(100)
      ..mark(200)
      ..space(100)
      ..space(200)
      ..mark(300);
    expect(writer.finish(), [300, 300, 300]);
  });

  test('Rhoss state matches bundled checksum and wire vector', () async {
    final logger = _RecordingLogger();
    final encoder = EncoderMapper(logger);
    final rhoss = await _loadView(protocolRepository, 'RHOSS');
    const bytes = [0xaa, 0x05, 0x60, 0, 0x50, 0x80, 0x54, 0, 0, 0, 0, 0x33];
    final expected = [
      3042,
      4248,
      for (final byte in bytes)
        for (var bit = 0; bit < 8; bit++) ...[
          648,
          (byte & (1 << bit)) == 0 ? 457 : 1545,
        ],
      648,
      457,
      648,
      100000,
    ];
    expect(
      encoder.encodeStateful(rhoss, {'mode': 'auto', 'power': true}),
      expected,
    );
    expect(logger.errors, isEmpty);
  });

  test(
    'Airwell requires previous state for an absolute power change',
    () async {
      final logger = _RecordingLogger();
      final encoder = EncoderMapper(logger);
      final airwell = await _loadView(protocolRepository, 'AIRWELL');

      expect(
        () => encoder.encodeStateful(airwell, {'power': true}),
        throwsArgumentError,
      );
      expect(logger.errors, hasLength(1));
      final absolute = encoder.encodeStateful(
        airwell,
        {'power': true},
        {'power': false},
      );
      expect(absolute, encoder.encodeStateful(airwell, {'powerToggle': true}));
      expect(
        absolute,
        encoder.encodeStateful(
          airwell,
          {'powerToggle': true},
          {'power': false},
        ),
      );
      expect(absolute.last, 100000);
    },
  );

  test('Midea timer and Follow Me replace inherited settings', () async {
    final encoder = EncoderMapper(_RecordingLogger());
    final midea = await _loadView(protocolRepository, 'MIDEA');
    const timer = {'onTimer': 60};
    const followMe = {'sensorEnabled': true, 'sensorTemperature': 23};
    expect(
      encoder.encodeStateful(midea, timer, followMe),
      encoder.encodeStateful(midea, timer),
    );
    expect(
      encoder.encodeStateful(midea, followMe, timer),
      encoder.encodeStateful(midea, followMe),
    );
    expect(
      () => encoder.encodeStateful(midea, {...timer, ...followMe}),
      throwsArgumentError,
    );
  });

  test('stateful direct commands require previous state diffs', () async {
    final encoder = EncoderMapper(_RecordingLogger());

    final samsung = await _loadView(protocolRepository, 'SAMSUNG_AC');
    expect(
      () => encoder.encodeStateful(samsung, {'power': false}),
      throwsArgumentError,
    );
    final powerOff = encoder.encodeStateful(
      samsung,
      {'power': false},
      {'power': true},
    );
    final powerOn = encoder.encodeStateful(
      samsung,
      {'power': true},
      {'power': false},
    );
    expect(powerOff, isNotEmpty);
    expect(powerOn, isNotEmpty);
    expect(powerOn, isNot(equals(powerOff)));

    final coolix = await _loadView(protocolRepository, 'COOLIX');
    final coolixBase = <String, Object?>{
      'power': true,
      'mode': 'cool',
      'temperature': 24,
      'fanSpeed': 'auto',
      'zoneFollow': false,
      'clean': false,
      'light': false,
      'sleep': false,
      'turbo': false,
      'verticalSwing': false,
    };
    final clean = encoder.encodeStateful(coolix, {
      ...coolixBase,
      'clean': true,
    }, coolixBase);
    expect(clean, isNotEmpty);
    expect(
      clean,
      isNot(equals(encoder.encodeStateful(coolix, coolixBase, coolixBase))),
    );
    expect(
      () => encoder.encodeStateful(coolix, {...coolixBase, 'clean': true}),
      throwsArgumentError,
    );

    final lg2 = await _loadView(protocolRepository, 'LG2');
    final lg2Base = <String, Object?>{
      'power': true,
      'mode': 'cool',
      'temperature': 22,
      'fanSpeed': 'low',
      'display': true,
      'horizontalSwing': false,
      'verticalSwing': 'off',
    };
    final swing = encoder.encodeStateful(lg2, {
      ...lg2Base,
      'verticalSwing': 'high',
    }, lg2Base);
    expect(swing, isNotEmpty);
    expect(
      () => encoder.encodeStateful(lg2, {...lg2Base, 'verticalSwing': 'high'}),
      throwsArgumentError,
    );

    final transcold = await _loadView(protocolRepository, 'TRANSCOLD');
    final transcoldBase = <String, Object?>{
      'power': true,
      'mode': 'cool',
      'fanSpeed': 'auto',
      'temperature': 22,
      'swing': false,
    };
    final swingToggle = encoder.encodeStateful(transcold, {
      ...transcoldBase,
      'swing': true,
    }, transcoldBase);
    expect(swingToggle, isNotEmpty);
    expect(
      () =>
          encoder.encodeStateful(transcold, {...transcoldBase, 'swing': true}),
      throwsArgumentError,
    );

    final midea = await _loadView(protocolRepository, 'MIDEA');
    final econo = encoder.encodeStateful(
      midea,
      {'econoToggle': true},
      {'econoToggle': false},
    );
    expect(econo, isNotEmpty);
    expect(
      () => encoder.encodeStateful(midea, {'econoToggle': true}),
      throwsArgumentError,
    );

    final toshiba = await _loadView(protocolRepository, 'TOSHIBA_AC');
    final toshibaSwing = encoder.encodeStateful(
      toshiba,
      {'swing': 'on'},
      {'swing': 'off'},
    );
    expect(toshibaSwing, isNotEmpty);
    expect(
      () => encoder.encodeStateful(toshiba, {'swing': 'on'}),
      throwsArgumentError,
    );
  });

  test('registry and validation rules cover the migration seeds', () async {
    final protocols = await db.query(
      'SELECT code, statefulness FROM protocols',
    );
    final statefulness = {
      for (final row in protocols) row['code']! as String: row['statefulness'],
    };
    final statefulCodes = {
      for (final entry in statefulness.entries)
        if (entry.value == 'stateful') entry.key,
    };
    final statelessCodes = {
      for (final entry in statefulness.entries)
        if (entry.value == 'stateless') entry.key,
    };

    expect(stateful.statefulCodecs.keys.toSet(), statefulCodes);
    expect(stateless.statelessCodecs.keys.toSet(), statelessCodes);
    expect(
      stateful.statefulCodecs.keys.toSet().intersection(
        stateless.statelessCodecs.keys.toSet(),
      ),
      isEmpty,
    );
    expect(
      (await db.query('''
        SELECT COUNT(*) AS total
        FROM protocol_button pb
        JOIN protocols p ON p.id = pb.protocol_id
        WHERE p.statefulness = 'stateful'
      ''')).first['total'],
      0,
    );
    expect(
      (await db.query('''
        SELECT COUNT(*) AS total
        FROM protocol_state ps
        JOIN protocols p ON p.id = ps.protocol_id
        WHERE p.statefulness = 'stateless'
      ''')).first['total'],
      0,
    );

    final views = <String, ProtocolView>{};
    for (final code in statefulness.keys) {
      views[code] = await _loadView(protocolRepository, code);
    }

    final stateRows = await db.query('''
      SELECT p.code AS protocol, s.code, ps.default_value, ps.minimum,
             ps.maximum, ps.step, ps.options
      FROM protocol_state ps
      JOIN protocols p ON p.id = ps.protocol_id
      JOIN states s ON s.id = ps.state_id
    ''');
    for (final row in stateRows) {
      final protocol = row['protocol']! as String;
      expect(statefulness[protocol], 'stateful');
      final code = row['code']! as String;
      final view = views[protocol]!;
      final entry = view.states.firstWhere((state) => state.state.code == code);
      expect(entry.protocolState.defaultValue, row['default_value']);
      expect(entry.protocolState.options, row['options']);
      expect(
        (
          entry.protocolState.minimum,
          entry.protocolState.maximum,
          entry.protocolState.step,
        ),
        (row['minimum'], row['maximum'], row['step']),
      );
    }

    final encoder = EncoderMapper(_RecordingLogger());
    final buttons = await db.query('''
      SELECT p.code AS protocol, b.code FROM protocol_button pb
      JOIN protocols p ON p.id = pb.protocol_id
      JOIN buttons b ON b.id = pb.button_id
    ''');
    for (final row in buttons) {
      final protocol = row['protocol']! as String;
      final code = row['code']! as String;
      expect(statefulness[protocol], 'stateless');
      final view = views[protocol]!;
      try {
        expect(
          encoder.encodeStateless(view, code),
          isNotEmpty,
          reason: '$protocol/$code',
        );
      } on UnsupportedError {
        // Documented buttons without a concrete waveform remain unsupported.
      }
    }
  });
}

Future<ProtocolView> _loadView(
  SqliteProtocolRepository repository,
  String code,
) async {
  final view = await repository.readViewByCode(code);
  if (view == null) {
    throw StateError('Missing protocol view: $code');
  }
  return view;
}

Future<void> _applyMigrations(Database database) async {
  final migrations =
      Directory('database/migrations')
          .listSync()
          .whereType<File>()
          .where((file) => file.path.endsWith('.sql'))
          .toList()
        ..sort((a, b) => a.path.compareTo(b.path));
  for (final file in migrations) {
    final batch = database.batch();
    for (final statement in _migrationStatements(file.readAsLinesSync())) {
      batch.execute(statement);
    }
    await batch.commit(noResult: true);
  }
}

/// Each migration statement ends on its own line. Trigger bodies end at END.
Iterable<String> _migrationStatements(List<String> lines) sync* {
  var statement = StringBuffer();
  var trigger = false;
  for (final line in lines) {
    final trimmed = line.trim();
    if (statement.isEmpty && (trimmed.isEmpty || trimmed.startsWith('--'))) {
      continue;
    }
    if (statement.isEmpty) trigger = trimmed.startsWith('CREATE TRIGGER ');
    statement.writeln(line);
    if (trigger ? trimmed == 'END;' : trimmed.endsWith(';')) {
      yield statement.toString();
      statement = StringBuffer();
    }
  }
  if (statement.isNotEmpty) {
    throw const FormatException('Incomplete migration statement');
  }
}

final class _RecordingLogger implements Logger {
  final errors = <(String, LogMeta?)>[];

  @override
  void error(String tag, String message, {LogMeta? meta}) {
    errors.add((tag, meta));
  }

  @override
  void debug(String tag, String message, {LogMeta? meta}) {}

  @override
  void info(String tag, String message, {LogMeta? meta}) {}

  @override
  void warn(String tag, String message, {LogMeta? meta}) {}
}
