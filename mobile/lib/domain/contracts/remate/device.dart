import '../../models/remate/device_details.dart';
import '../../models/remate/scanned_device.dart';

abstract interface class Device {
  bool isConnected();
  Stream<List<ScannedDevice>> scanDevices();
  Future<void> sendCommand(List<int> waveform);
  Future<DeviceDetails> readDetails();
  Future<void> connect(String deviceId);
}
