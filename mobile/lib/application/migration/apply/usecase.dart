import '../../../domain/contracts/repository/migration.dart';
import '../../../domain/contracts/utility/db.dart';
import '../../../domain/contracts/utility/logger.dart';
import '../../../domain/models/schema/migration.dart';
import '../../../domain/usecases/migration/apply.dart';
import 'migration_statements.dart';

final class ApplyMigrationUsecase implements ApplyMigration {
  const ApplyMigrationUsecase({
    required this.logger,
    required this.migrationRepository,
    required this.db,
    required this.migrationQueries,
  });

  final Logger logger;
  final MigrationRepository migrationRepository;
  final Db db;
  final Map<String, String> migrationQueries;

  static const _tag = 'ApplyMigrationUsecase';

  @override
  Future<void> apply() async {
    _MigrationScript? applying;
    try {
      final scripts = _parseScripts();
      final bootstrap = scripts.where((script) => script.version == 0);
      if (bootstrap.isNotEmpty && !await _migrationsTableExists()) {
        await db.tx((tx) async {
          for (final script in bootstrap) {
            applying = script;
            for (final statement in splitMigrationStatements(script.query)) {
              await tx.execute(statement);
            }
          }
        });
      }

      final current = await migrationRepository.read();
      var hasRecord = current != null;
      var lastVersion = current?.version ?? 0;

      for (final script in scripts) {
        if (script.version <= 0 || script.version <= lastVersion) {
          continue;
        }
        applying = script;
        final statements = splitMigrationStatements(script.query)
            .toList(growable: false);
        await db.tx((tx) async {
          for (final statement in statements) {
            await tx.execute(statement);
          }
          if (hasRecord) {
            await migrationRepository.update(
              MigrationUpdate(version: script.version, name: script.name),
              db: tx,
            );
          } else {
            await migrationRepository.idempotentCreate(
              Migration(
                version: script.version,
                name: script.name,
                appliedAt: DateTime.now().toUtc().toIso8601String(),
              ),
              db: tx,
            );
          }
        });
        hasRecord = true;
        lastVersion = script.version;
      }
    } catch (error) {
      logger.error(
        '$_tag/apply',
        'Failed to apply migrations',
        meta: {
          'version': applying?.version,
          'filename': applying?.filename,
          'error': error.toString(),
        },
      );
      rethrow;
    }
  }

  List<_MigrationScript> _parseScripts() {
    final scripts = <_MigrationScript>[];
    final versions = <int>{};
    for (final entry in migrationQueries.entries) {
      final filename = entry.key.replaceAll('\\', '/').split('/').last;
      final stem = filename.toLowerCase().endsWith('.sql')
          ? filename.substring(0, filename.length - 4)
          : filename;
      final match = RegExp(r'^(\d+)[_-]?(.*)$').firstMatch(stem);
      if (match == null) {
        throw FormatException('Migration filename has no version: $filename');
      }
      final version = int.parse(match.group(1)!);
      if (!versions.add(version)) {
        throw FormatException('Duplicate migration version: $version');
      }
      scripts.add(
        _MigrationScript(
          version: version,
          filename: filename,
          name: stem,
          query: entry.value,
        ),
      );
    }
    scripts.sort((a, b) {
      final byVersion = a.version.compareTo(b.version);
      return byVersion != 0 ? byVersion : a.filename.compareTo(b.filename);
    });
    return scripts;
  }

  Future<bool> _migrationsTableExists() async {
    final rows = await db.query(
      "SELECT name FROM sqlite_master WHERE type = 'table' AND name = 'migrations'",
    );
    return rows.isNotEmpty;
  }
}

final class _MigrationScript {
  const _MigrationScript({
    required this.version,
    required this.filename,
    required this.name,
    required this.query,
  });

  final int version;
  final String filename;
  final String name;
  final String query;
}
