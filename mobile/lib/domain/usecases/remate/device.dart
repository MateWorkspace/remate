import '../../models/remate/device_details.dart';
import '../../models/remate/scanned_device.dart';

abstract interface class Device {
  bool isConnected();
  Future<DeviceDetails> readDetails();
  Future<void> prepareBluetooth();
  Stream<List<ScannedDevice>> scanDevices();
  Future<void> connect(String deviceId);
  Future<void> disconnect();

  Future<void> sendStatelessCommand(int protocolId, String button);
  Future<void> sendStatefulCommand(
    int protocolId,
    Map<String, Object?> targetState,
  );
}
