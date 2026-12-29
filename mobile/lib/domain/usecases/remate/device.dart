import '../../models/remate/device_details.dart';

abstract interface class Device {
  bool isConnected();
  Future<DeviceDetails> readDetails();

  Future<void> sendStatelessCommand(int protocolId, String button);
  Future<void> sendStatefulCommand(
    int protocolId,
    Map<String, Object?> targetState,
  );
}
