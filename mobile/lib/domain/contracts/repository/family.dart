import '../../models/schema/family.dart';
import '../utility/db.dart';
import 'pagination.dart';

abstract interface class FamilyRepository {
  Future<Family> create(Family value, {Db? db});
  Future<Family?> read(int id, {Db? db});
  Future<Family?> readBySlug(String slug, {Db? db});
  Future<Family> update(int id, FamilyUpdate value, {Db? db});
  Future<void> delete(int id, {Db? db});
  Future<Page<Family>> list(PageRequest request, {Db? db});
  Future<Page<Family>> search(String query, PageRequest request, {Db? db});
}

final class FamilyUpdate {
  const FamilyUpdate({this.slug, this.name});

  final String? slug;
  final String? name;

  Map<String, Object?> toMap() => {'slug': slug, 'name': name};
}
