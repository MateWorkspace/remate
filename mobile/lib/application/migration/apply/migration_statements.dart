/// Splits a migration script into executable SQL statements.
///
/// Each migration statement ends on its own line. Trigger bodies end at `END;`.
Iterable<String> splitMigrationStatements(String query) sync* {
  final lines = query.split(RegExp(r'\r?\n'));
  final statement = StringBuffer();
  var trigger = false;

  for (final line in lines) {
    final trimmed = line.trim();
    if (statement.isEmpty && (trimmed.isEmpty || trimmed.startsWith('--'))) {
      continue;
    }
    if (statement.isEmpty) {
      trigger = trimmed.startsWith('CREATE TRIGGER ');
    }
    statement.writeln(line);
    if (trigger ? trimmed == 'END;' : trimmed.endsWith(';')) {
      yield statement.toString();
      statement.clear();
    }
  }

  if (statement.isNotEmpty) {
    throw const FormatException('Incomplete migration statement');
  }
}
