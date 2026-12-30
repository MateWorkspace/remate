import '../schema/brand.dart';
import '../schema/brand_family_protocol.dart';
import '../schema/family.dart';
import '../schema/protocol.dart';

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
