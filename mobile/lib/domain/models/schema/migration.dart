final class Migration {
  const Migration({
    required this.version,
    required this.name,
    required this.appliedAt,
  }) : assert(version > 0);

  factory Migration.fromMap(Map<String, Object?> map) => Migration(
    version: map['version'] as int,
    name: map['name'] as String,
    appliedAt: map['applied_at'] as String,
  );

  final int version;
  final String name;
  final String appliedAt;

  Map<String, Object?> toMap() => {
    'version': version,
    'name': name,
    'applied_at': appliedAt,
  };
}
