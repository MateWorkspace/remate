import '../../models/remate/device_details.dart';
import '../../models/remate/scanned_device.dart';

abstract interface class Device {
  bool isConnected();
  Stream<List<ScannedDevice>> scanDevices();
  Future<DeviceDetails> readDetails();
  Future<void> connect(String deviceId);

  Future<void> sendStatelessCommand(int protocolId, String button);
  Future<void> sendStatefulCommand(
    int protocolId,
    Map<String, Object?> targetState,
  );
}
