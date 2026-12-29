import '../../../domain/contracts/repository/pagination.dart';
import '../../../domain/models/schema/brand_family_protocol.dart';

typedef SqlQuery = ({String sql, List<Object?> parameters});

const _baseSelect =
    'SELECT '
    'bfp.brand_id AS bfp_brand_id, '
    'bfp.family_id AS bfp_family_id, '
    'bfp.protocol_id AS bfp_protocol_id, '
    'b.id AS brand_id, '
    'b.slug AS brand_slug, '
    'b.name AS brand_name, '
    'f.id AS family_id, '
    'f.slug AS family_slug, '
    'f.name AS family_name, '
    'p.id AS protocol_id, '
    'p.code AS protocol_code, '
    'p.name AS protocol_name, '
    'p.description AS protocol_description, '
    'p.statefulness AS protocol_statefulness '
    'FROM brand_family_protocols bfp '
    'JOIN brands b ON b.id = bfp.brand_id '
    'JOIN families f ON f.id = bfp.family_id '
    'JOIN protocols p ON p.id = bfp.protocol_id';

SqlQuery buildCreateBrandFamilyProtocol(BrandFamilyProtocol value) => (
  sql:
      'INSERT INTO brand_family_protocols '
      '(brand_id, family_id, protocol_id) VALUES (?, ?, ?)',
  parameters: [value.brandId, value.familyId, value.protocolId],
);

SqlQuery buildReadBrandFamilyProtocol(
  int brandId,
  int familyId,
  int protocolId,
) => (
  sql:
      '$_baseSelect '
      'WHERE bfp.brand_id = ? AND bfp.family_id = ? AND bfp.protocol_id = ? '
      'LIMIT 1',
  parameters: [brandId, familyId, protocolId],
);

SqlQuery buildDeleteBrandFamilyProtocol(
  int brandId,
  int familyId,
  int protocolId,
) => (
  sql:
      'DELETE FROM brand_family_protocols '
      'WHERE brand_id = ? AND family_id = ? AND protocol_id = ?',
  parameters: [brandId, familyId, protocolId],
);

SqlQuery buildListBrandFamilyProtocols(
  PageRequest request, {
  int? brandId,
  int? familyId,
  int? protocolId,
}) {
  final conditions = <String>[];
  final parameters = <Object?>[];
  if (brandId != null) {
    conditions.add('bfp.brand_id = ?');
    parameters.add(brandId);
  }
  if (familyId != null) {
    conditions.add('bfp.family_id = ?');
    parameters.add(familyId);
  }
  if (protocolId != null) {
    conditions.add('bfp.protocol_id = ?');
    parameters.add(protocolId);
  }
  final where = conditions.isEmpty ? '' : ' WHERE ${conditions.join(' AND ')}';
  parameters.addAll([request.pageSize, request.offset]);
  return (
    sql:
        '$_baseSelect$where '
        'ORDER BY bfp.brand_id, bfp.family_id, bfp.protocol_id '
        'LIMIT ? OFFSET ?',
    parameters: parameters,
  );
}

SqlQuery buildCountBrandFamilyProtocols({
  int? brandId,
  int? familyId,
  int? protocolId,
}) {
  final conditions = <String>[];
  final parameters = <Object?>[];
  if (brandId != null) {
    conditions.add('brand_id = ?');
    parameters.add(brandId);
  }
  if (familyId != null) {
    conditions.add('family_id = ?');
    parameters.add(familyId);
  }
  if (protocolId != null) {
    conditions.add('protocol_id = ?');
    parameters.add(protocolId);
  }
  final where = conditions.isEmpty ? '' : ' WHERE ${conditions.join(' AND ')}';
  return (
    sql: 'SELECT COUNT(*) AS total FROM brand_family_protocols$where',
    parameters: parameters,
  );
}
