final class BrandFamilyProtocol {
  const BrandFamilyProtocol({
    required this.brandId,
    required this.familyId,
    required this.protocolId,
  });

  factory BrandFamilyProtocol.fromMap(Map<String, Object?> map) =>
      BrandFamilyProtocol(
        brandId: map['brand_id'] as int,
        familyId: map['family_id'] as int,
        protocolId: map['protocol_id'] as int,
      );

  final int brandId;
  final int familyId;
  final int protocolId;

  Map<String, Object?> toMap() => {
    'brand_id': brandId,
    'family_id': familyId,
    'protocol_id': protocolId,
  };
}
