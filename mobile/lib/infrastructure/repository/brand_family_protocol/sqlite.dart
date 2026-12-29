import '../../../domain/contracts/repository/brand_family_protocol.dart';
import '../../../domain/contracts/repository/pagination.dart';
import '../../../domain/contracts/utility/db.dart';
import '../../../domain/contracts/utility/logger.dart';
import '../../../domain/models/schema/brand.dart';
import '../../../domain/models/schema/brand_family_protocol.dart';
import '../../../domain/models/schema/family.dart';
import '../../../domain/models/schema/protocol.dart';
import 'sqlite_query.dart';

final class SqliteBrandFamilyProtocolRepository
    implements BrandFamilyProtocolRepository {
  const SqliteBrandFamilyProtocolRepository(this._db, this._logger);

  final Db _db;
  final Logger _logger;

  static const _tag = 'SqliteBrandFamilyProtocolRepository';

  @override
  Future<BrandFamilyProtocolView> create(
    BrandFamilyProtocol value, {
    Db? db,
  }) async {
    Db activeDb = _db;
    if (db != null) {
      activeDb = db;
    }
    try {
      final query = buildCreateBrandFamilyProtocol(value);
      await activeDb.execute(query.sql, query.parameters);
      final view = await _read(
        activeDb,
        value.brandId,
        value.familyId,
        value.protocolId,
      );
      if (view == null) {
        throw StateError(
          'Brand family protocol '
          '(${value.brandId}, ${value.familyId}, ${value.protocolId}) '
          'was not found after creation.',
        );
      }
      return view;
    } catch (error) {
      _logger.error(
        '$_tag/create',
        'Failed to create brand family protocol',
        meta: {'brandFamilyProtocol': value.toMap(), 'error': error.toString()},
      );
      rethrow;
    }
  }

  @override
  Future<BrandFamilyProtocolView?> read({
    required int brandId,
    required int familyId,
    required int protocolId,
    Db? db,
  }) async {
    Db activeDb = _db;
    if (db != null) {
      activeDb = db;
    }
    try {
      return await _read(activeDb, brandId, familyId, protocolId);
    } catch (error) {
      _logger.error(
        '$_tag/read',
        'Failed to read brand family protocol',
        meta: {
          'brandId': brandId,
          'familyId': familyId,
          'protocolId': protocolId,
          'error': error.toString(),
        },
      );
      rethrow;
    }
  }

  @override
  Future<void> delete({
    required int brandId,
    required int familyId,
    required int protocolId,
    Db? db,
  }) async {
    Db activeDb = _db;
    if (db != null) {
      activeDb = db;
    }
    try {
      final query = buildDeleteBrandFamilyProtocol(
        brandId,
        familyId,
        protocolId,
      );
      final affected = await activeDb.execute(query.sql, query.parameters);
      if (affected == 0) {
        _logger.warn(
          '$_tag/delete',
          'Brand family protocol delete affected no rows',
          meta: {
            'brandId': brandId,
            'familyId': familyId,
            'protocolId': protocolId,
          },
        );
      }
    } catch (error) {
      _logger.error(
        '$_tag/delete',
        'Failed to delete brand family protocol',
        meta: {
          'brandId': brandId,
          'familyId': familyId,
          'protocolId': protocolId,
          'error': error.toString(),
        },
      );
      rethrow;
    }
  }

  @override
  Future<Page<BrandFamilyProtocolView>> list(
    PageRequest request, {
    int? brandId,
    int? familyId,
    int? protocolId,
    Db? db,
  }) async {
    Db activeDb = _db;
    if (db != null) {
      activeDb = db;
    }
    try {
      final query = buildListBrandFamilyProtocols(
        request,
        brandId: brandId,
        familyId: familyId,
        protocolId: protocolId,
      );
      final countQuery = buildCountBrandFamilyProtocols(
        brandId: brandId,
        familyId: familyId,
        protocolId: protocolId,
      );
      final rows = await activeDb.query(query.sql, query.parameters);
      final countRows = await activeDb.query(
        countQuery.sql,
        countQuery.parameters,
      );
      final total = countRows.isEmpty ? 0 : countRows.first['total'] as int;
      return Page(
        items: rows.map(_mapView).toList(),
        total: total,
        request: request,
      );
    } catch (error) {
      _logger.error(
        '$_tag/list',
        'Failed to list brand family protocols',
        meta: {
          'brandId': brandId,
          'familyId': familyId,
          'protocolId': protocolId,
          'page': request.page,
          'pageSize': request.pageSize,
          'error': error.toString(),
        },
      );
      rethrow;
    }
  }

  Future<BrandFamilyProtocolView?> _read(
    Db db,
    int brandId,
    int familyId,
    int protocolId,
  ) async {
    final query = buildReadBrandFamilyProtocol(brandId, familyId, protocolId);
    final rows = await db.query(query.sql, query.parameters);
    return rows.isEmpty ? null : _mapView(rows.first);
  }

  BrandFamilyProtocolView _mapView(Map<String, Object?> row) {
    return BrandFamilyProtocolView(
      brandFamilyProtocol: BrandFamilyProtocol(
        brandId: row['bfp_brand_id'] as int,
        familyId: row['bfp_family_id'] as int,
        protocolId: row['bfp_protocol_id'] as int,
      ),
      brand: Brand(
        id: row['brand_id'] as int,
        slug: row['brand_slug'] as String,
        name: row['brand_name'] as String,
      ),
      family: Family(
        id: row['family_id'] as int,
        slug: row['family_slug'] as String,
        name: row['family_name'] as String,
      ),
      protocol: Protocol(
        id: row['protocol_id'] as int,
        code: row['protocol_code'] as String,
        name: row['protocol_name'] as String,
        description: row['protocol_description'] as String,
        statefulness: row['protocol_statefulness'] as String,
      ),
    );
  }
}
