final class DeviceDetails {
  const DeviceDetails({
    required this.protocolVersion,
    required this.firmwareVersion,
    required this.hardwareMac,
  });

  final int protocolVersion;
  final String firmwareVersion;
  final String hardwareMac;
}
