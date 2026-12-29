final class Brand {
  const Brand({required this.id, required this.slug, required this.name});

  factory Brand.fromMap(Map<String, Object?> map) => Brand(
    id: map['id'] as int,
    slug: map['slug'] as String,
    name: map['name'] as String,
  );

  final int id;
  final String slug;
  final String name;

  Map<String, Object?> toMap() => {'id': id, 'slug': slug, 'name': name};
}
