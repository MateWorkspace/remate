final class Family {
  const Family({required this.id, required this.slug, required this.name});

  factory Family.fromMap(Map<String, Object?> map) => Family(
    id: map['id'] as int,
    slug: map['slug'] as String,
    name: map['name'] as String,
  );

  final int id;
  final String slug;
  final String name;

  Map<String, Object?> toMap() => {'id': id, 'slug': slug, 'name': name};
}
