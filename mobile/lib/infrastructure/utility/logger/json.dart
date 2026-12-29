import 'dart:convert';

import '../../../domain/contracts/utility/logger.dart';
import '../../../domain/models/logger/level.dart';
import '../../../domain/models/logger/meta.dart';
import 'utils.dart';

class JsonLogger implements Logger {
  const JsonLogger();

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
    final entry = {
      'timestamp': DateTime.now().toUtc().toIso8601String(),
      'level': level.value,
      'tag': tag,
      'message': message,
      'meta': normalizeLogValue(meta ?? const <String, Object?>{}),
    };
    // ignore: avoid_print
    print(jsonEncode(entry));
  }
}
