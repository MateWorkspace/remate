import '../../models/remate/device_details.dart';

abstract interface class Device {
  bool isConnected();
  Future<void> sendCommand(List<int> waveform);
  Future<DeviceDetails> readDetails();
}
