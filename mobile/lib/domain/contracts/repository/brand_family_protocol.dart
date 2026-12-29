import '../../models/schema/brand.dart';
import '../../models/schema/brand_family_protocol.dart';
import '../../models/schema/family.dart';
import '../../models/schema/protocol.dart';
import '../utility/db.dart';
import 'pagination.dart';

abstract interface class BrandFamilyProtocolRepository {
  Future<BrandFamilyProtocolView> create(BrandFamilyProtocol value, {Db? db});
  Future<BrandFamilyProtocolView?> read({
    required int brandId,
    required int familyId,
    required int protocolId,
    Db? db,
  });
  Future<void> delete({
    required int brandId,
    required int familyId,
    required int protocolId,
    Db? db,
  });
  Future<Page<BrandFamilyProtocolView>> list(
    PageRequest request, {
    int? brandId,
    int? familyId,
    int? protocolId,
    Db? db,
  });
}

final class BrandFamilyProtocolView {
  const BrandFamilyProtocolView({
    required this.brandFamilyProtocol,
    required this.brand,
    required this.family,
    required this.protocol,
  });

  final BrandFamilyProtocol brandFamilyProtocol;
  final Brand brand;
  final Family family;
  final Protocol protocol;
}
