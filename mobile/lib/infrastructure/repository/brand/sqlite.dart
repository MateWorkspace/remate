import '../../../domain/contracts/repository/brand.dart';
import '../../../domain/contracts/repository/pagination.dart';
import '../../../domain/contracts/utility/db.dart';
import '../../../domain/contracts/utility/logger.dart';
import '../../../domain/models/schema/brand.dart';
import 'sqlite_query.dart';

final class SqliteBrandRepository implements BrandRepository {
  const SqliteBrandRepository(this._db, this._logger);

  final Db _db;
  final Logger _logger;

  static const _tag = 'SqliteBrandRepository';

  @override
  Future<Brand> create(Brand value, {Db? db}) async {
    Db activeDb = _db;
    if (db != null) {
      activeDb = db;
    }
    try {
      final query = buildCreateBrand(value);
      await activeDb.execute(query.sql, query.parameters);
      return value;
    } catch (error) {
      _logger.error(
        '$_tag/create',
        'Failed to create brand',
        meta: {'brand': value.toMap(), 'error': error.toString()},
      );
      rethrow;
    }
  }

  @override
  Future<Brand?> read(int id, {Db? db}) async {
    Db activeDb = _db;
    if (db != null) {
      activeDb = db;
    }
    try {
      final query = buildReadBrand(id);
      final rows = await activeDb.query(query.sql, query.parameters);
      return rows.isEmpty ? null : Brand.fromMap(rows.first);
    } catch (error) {
      _logger.error(
        '$_tag/read',
        'Failed to read brand',
        meta: {'id': id, 'error': error.toString()},
      );
      rethrow;
    }
  }

  @override
  Future<Brand?> readBySlug(String slug, {Db? db}) async {
    Db activeDb = _db;
    if (db != null) {
      activeDb = db;
    }
    try {
      final query = buildReadBrandBySlug(slug);
      final rows = await activeDb.query(query.sql, query.parameters);
      return rows.isEmpty ? null : Brand.fromMap(rows.first);
    } catch (error) {
      _logger.error(
        '$_tag/readBySlug',
        'Failed to read brand by slug',
        meta: {'slug': slug, 'error': error.toString()},
      );
      rethrow;
    }
  }

  @override
  Future<Brand> update(int id, BrandUpdate value, {Db? db}) async {
    Db activeDb = _db;
    if (db != null) {
      activeDb = db;
    }
    try {
      final query = buildUpdateBrand(id, value);
      if (query != null) {
        final affected = await activeDb.execute(query.sql, query.parameters);
        if (affected == 0) {
          throw StateError('Brand $id was not found.');
        }
      }
      final readQuery = buildReadBrand(id);
      final rows = await activeDb.query(readQuery.sql, readQuery.parameters);
      if (rows.isEmpty) {
        throw StateError('Brand $id was not found.');
      }
      return Brand.fromMap(rows.first);
    } catch (error) {
      _logger.error(
        '$_tag/update',
        'Failed to update brand',
        meta: {'id': id, 'update': value.toMap(), 'error': error.toString()},
      );
      rethrow;
    }
  }

  @override
  Future<void> delete(int id, {Db? db}) async {
    Db activeDb = _db;
    if (db != null) {
      activeDb = db;
    }
    try {
      final query = buildDeleteBrand(id);
      final affected = await activeDb.execute(query.sql, query.parameters);
      if (affected == 0) {
        _logger.warn(
          '$_tag/delete',
          'Brand delete affected no rows',
          meta: {'id': id},
        );
      }
    } catch (error) {
      _logger.error(
        '$_tag/delete',
        'Failed to delete brand',
        meta: {'id': id, 'error': error.toString()},
      );
      rethrow;
    }
  }

  @override
  Future<Page<Brand>> list(PageRequest request, {Db? db}) async {
    Db activeDb = _db;
    if (db != null) {
      activeDb = db;
    }
    try {
      final query = buildListBrands(request);
      final countQuery = buildCountBrands();
      final rows = await activeDb.query(query.sql, query.parameters);
      final countRows = await activeDb.query(
        countQuery.sql,
        countQuery.parameters,
      );
      final total = countRows.isEmpty ? 0 : countRows.first['total'] as int;
      return Page(
        items: rows.map(Brand.fromMap).toList(),
        total: total,
        request: request,
      );
    } catch (error) {
      _logger.error(
        '$_tag/list',
        'Failed to list brands',
        meta: {
          'page': request.page,
          'pageSize': request.pageSize,
          'error': error.toString(),
        },
      );
      rethrow;
    }
  }

  @override
  Future<Page<Brand>> search(
    String query,
    PageRequest request, {
    Db? db,
  }) async {
    Db activeDb = _db;
    if (db != null) {
      activeDb = db;
    }
    try {
      final searchQuery = buildSearchBrands(query, request);
      final countQuery = buildCountSearchBrands(query);
      final rows = await activeDb.query(
        searchQuery.sql,
        searchQuery.parameters,
      );
      final countRows = await activeDb.query(
        countQuery.sql,
        countQuery.parameters,
      );
      final total = countRows.isEmpty ? 0 : countRows.first['total'] as int;
      return Page(
        items: rows.map(Brand.fromMap).toList(),
        total: total,
        request: request,
      );
    } catch (error) {
      _logger.error(
        '$_tag/search',
        'Failed to search brands',
        meta: {
          'query': query,
          'page': request.page,
          'pageSize': request.pageSize,
          'error': error.toString(),
        },
      );
      rethrow;
    }
  }
}
