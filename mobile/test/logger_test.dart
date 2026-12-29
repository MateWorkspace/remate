import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/domain/contracts/utility/logger.dart';
import 'package:mobile/infrastructure/utility/logger/json.dart';
import 'package:mobile/infrastructure/utility/logger/plain.dart';

void main() {
  test('JSON logger writes a timestamp, level, and structured metadata', () {
    final cycle = <Object?>[];
    cycle.add(cycle);
    final Logger logger = JsonLogger();
    final lines = _captureLogs(() {
      logger.error(
        'Sync',
        'failed',
        meta: {
          'object': _JsonValue(),
          'fallback': _TextValue(),
          'cycle': cycle,
          'number': double.infinity,
        },
      );
      logger.warn('Sync', 'retrying');
    });

    final entry = jsonDecode(lines.first) as Map<String, dynamic>;
    expect(DateTime.parse(entry['timestamp'] as String).isUtc, isTrue);
    expect(entry['level'], 'ERROR');
    expect(entry['tag'], 'Sync');
    expect(entry['message'], 'failed');
    expect(entry['meta'], {
      'object': {
        'nested': [1, null, true],
      },
      'fallback': 'custom text',
      'cycle': ['[Circular]'],
      'number': 'Infinity',
    });
    expect(jsonDecode(lines.last), containsPair('level', 'WARN'));
    expect(jsonDecode(lines.last), containsPair('meta', isEmpty));
  });

  test('plain logger appends metadata to a single timestamped line', () {
    final Logger logger = PlainLogger();
    final lines = _captureLogs(() {
      logger.info(
        'Sync',
        'done\nnow',
        meta: {'attempt': 2, 'custom': _TextValue(), 'object': _JsonValue()},
      );
      logger.debug('Sync', 'finished');
    });

    expect(DateTime.parse(lines.first.split(' ').first).isUtc, isTrue);
    expect(
      lines.first,
      endsWith(
        r' INFO [Sync] done\nnow attempt=2, custom=custom text, object={"nested":[1,null,true]}',
      ),
    );
    expect(lines.last, endsWith(' DEBUG [Sync] finished'));
  });
}

List<String> _captureLogs(void Function() log) {
  final lines = <String>[];
  runZoned(
    log,
    zoneSpecification: ZoneSpecification(
      print: (self, parent, zone, line) => lines.add(line),
    ),
  );
  return lines;
}

class _JsonValue {
  Object toJson() => {
    'nested': [1, null, true],
  };
}

class _TextValue {
  @override
  String toString() => 'custom text';
}
