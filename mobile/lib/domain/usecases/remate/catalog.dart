import '../../contracts/repository/brand_family_protocol.dart';
import '../../contracts/repository/pagination.dart';
import '../../contracts/repository/protocol_state.dart';
import '../../models/remate/protocol_view.dart';
import '../../models/schema/brand.dart';
import '../../models/schema/button.dart';
import '../../models/schema/family.dart';
import '../../models/schema/protocol.dart';
import '../../models/schema/state.dart';

abstract interface class Catalog {
  Future<Page<Brand>> listBrands(PageRequest request);
  Future<Page<Brand>> searchBrands(String query, PageRequest request);
  Future<Brand?> readBrand(int id);
  Future<Brand?> readBrandBySlug(String slug);

  Future<Page<Family>> listFamilies(PageRequest request);
  Future<Page<Family>> searchFamilies(String query, PageRequest request);
  Future<Family?> readFamily(int id);
  Future<Family?> readFamilyBySlug(String slug);

  Future<Page<Protocol>> listProtocols(PageRequest request);
  Future<Page<Protocol>> searchProtocols(String query, PageRequest request);
  Future<Protocol?> readProtocol(int id);
  Future<Protocol?> readProtocolByCode(String code);
  Future<ProtocolView?> readProtocolView(int id);
  Future<ProtocolView?> readProtocolViewByCode(String code);
  Future<List<ProtocolStateView>> readProtocolStates(int protocolId);

  Future<Page<BrandFamilyProtocolView>> listBrandFamilyProtocols(
    PageRequest request, {
    int? brandId,
    int? familyId,
    int? protocolId,
  });
  Future<Page<BrandFamilyProtocolView>> searchBrandFamilyProtocols(
    String query,
    PageRequest request, {
    int? brandId,
    int? familyId,
    int? protocolId,
  });
  Future<BrandFamilyProtocolView?> readBrandFamilyProtocol({
    required int brandId,
    required int familyId,
    required int protocolId,
  });

  Future<Page<Button>> listButtons(PageRequest request);
  Future<Page<Button>> searchButtons(String query, PageRequest request);
  Future<Button?> readButton(int id);
  Future<Button?> readButtonByCode(String code);

  Future<Page<State>> listStates(PageRequest request);
  Future<Page<State>> searchStates(String query, PageRequest request);
  Future<State?> readState(int id);
  Future<State?> readStateByCode(String code);
}
