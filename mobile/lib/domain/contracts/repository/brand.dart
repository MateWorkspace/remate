import '../../models/schema/brand.dart';
import '../utility/db.dart';
import 'pagination.dart';

abstract interface class BrandRepository {
  Future<Brand> create(Brand value, {Db? db});
  Future<Brand?> read(int id, {Db? db});
  Future<Brand?> readBySlug(String slug, {Db? db});
  Future<Brand> update(int id, BrandUpdate value, {Db? db});
  Future<void> delete(int id, {Db? db});
  Future<Page<Brand>> list(PageRequest request, {Db? db});
  Future<Page<Brand>> search(String query, PageRequest request, {Db? db});
}

final class BrandUpdate {
  const BrandUpdate({this.slug, this.name});

  final String? slug;
  final String? name;

  Map<String, Object?> toMap() => {'slug': slug, 'name': name};
}
