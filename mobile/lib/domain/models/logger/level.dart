enum LogLevel {
  error('ERROR'),
  warn('WARN'),
  info('INFO'),
  debug('DEBUG');

  const LogLevel(this.value);

  final String value;
}

const Map<LogLevel, int> logLevelOrder = {
  LogLevel.error: 0,
  LogLevel.warn: 1,
  LogLevel.info: 2,
  LogLevel.debug: 3,
};
