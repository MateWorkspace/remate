import 'dart:convert';

import '../../../domain/contracts/utility/logger.dart';
import '../../../domain/models/logger/level.dart';
import '../../../domain/models/logger/meta.dart';
import 'utils.dart';

class PlainLogger implements Logger {
  const PlainLogger();

  @override
  void error(String tag, String message, {LogMeta? meta}) =>
      _log(LogLevel.error, tag, message, meta);

  @override
  void warn(String tag, String message, {LogMeta? meta}) =>
      _log(LogLevel.warn, tag, message, meta);

  @override
  void info(String tag, String message, {LogMeta? meta}) =>
      _log(LogLevel.info, tag, message, meta);

  @override
  void debug(String tag, String message, {LogMeta? meta}) =>
      _log(LogLevel.debug, tag, message, meta);

  void _log(LogLevel level, String tag, String message, LogMeta? meta) {
    final timestamp = DateTime.now().toUtc().toIso8601String();
    final line = StringBuffer('$timestamp ${level.value} [$tag] $message');
    if (meta != null && meta.isNotEmpty) {
      line.write(' ');
      line.writeAll(
        meta.entries.map((entry) {
          final value = normalizeLogValue(entry.value);
          final text = value is String ? value : jsonEncode(value);
          return '${entry.key}=$text';
        }),
        ', ',
      );
    }

    // ignore: avoid_print
    print(line.toString().replaceAll('\r', r'\r').replaceAll('\n', r'\n'));
  }
}
