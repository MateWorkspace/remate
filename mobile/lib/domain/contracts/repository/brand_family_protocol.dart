import '../../models/remate/brand_family_protocol_view.dart';
import '../../models/schema/brand_family_protocol.dart';
import '../utility/db.dart';
import 'pagination.dart';

export '../../models/remate/brand_family_protocol_view.dart';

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
