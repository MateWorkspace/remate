import '../../models/schema/migration.dart';
import '../utility/db.dart';

abstract interface class MigrationRepository {
  Future<Migration> idempotentCreate(Migration migration, {Db? db});
  Future<Migration?> read({Db? db});
  Future<Migration> update(MigrationUpdate value, {Db? db});
}

final class MigrationUpdate {
  const MigrationUpdate({this.version, this.name, this.appliedAt})
    : assert(version == null || version > 0);

  final int? version;
  final String? name;
  final String? appliedAt;

  Map<String, Object?> toMap() => {
    'version': version,
    'name': name,
    'applied_at': appliedAt,
  };
}
