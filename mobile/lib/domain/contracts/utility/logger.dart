import '../../models/logger/meta.dart';

abstract interface class Logger {
  void error(String tag, String message, {LogMeta? meta});
  void warn(String tag, String message, {LogMeta? meta});
  void info(String tag, String message, {LogMeta? meta});
  void debug(String tag, String message, {LogMeta? meta});
}
