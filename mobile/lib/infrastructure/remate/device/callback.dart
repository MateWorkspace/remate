import '../../../domain/contracts/remate/device.dart';
import '../../../domain/contracts/utility/logger.dart';
import '../../../domain/models/remate/device_details.dart';
import '../../../domain/models/remate/scanned_device.dart';

typedef IsConnectedFn = bool Function();
typedef ScanDevicesFn = Stream<List<ScannedDevice>> Function();
typedef SendCommandFn = Future<void> Function(List<int> waveform);
typedef ReadDetailsFn = Future<DeviceDetails> Function();
typedef PrepareBluetoothFn = Future<void> Function();
typedef ConnectDeviceFn = Future<void> Function(String deviceId);
typedef DisconnectDeviceFn = Future<void> Function();

final class CallbackDevice implements Device {
  const CallbackDevice(
    this._logger, {
    required this.isConnectedFn,
    required this.sendCommandFn,
    required this.readDetailsFn,
    required this.prepareBluetoothFn,
    required this.scanDevicesFn,
    required this.connectDeviceFn,
    required this.disconnectDeviceFn,
  });

  final Logger _logger;
  final IsConnectedFn isConnectedFn;
  final ScanDevicesFn scanDevicesFn;
  final PrepareBluetoothFn prepareBluetoothFn;
  final SendCommandFn sendCommandFn;
  final ReadDetailsFn readDetailsFn;
  final ConnectDeviceFn connectDeviceFn;
  final DisconnectDeviceFn disconnectDeviceFn;

  static const _tag = 'CallbackDevice';

  @override
  bool isConnected() {
    try {
      return isConnectedFn();
    } catch (error) {
      _logger.error(
        '$_tag/isConnected',
        'Failed to check device connection',
        meta: {'error': error.toString()},
      );
      rethrow;
    }
  }

  @override
  Future<void> prepareBluetooth() async {
    try {
      await prepareBluetoothFn();
    } catch (error) {
      _logger.error(
        '$_tag/prepareBluetooth',
        'Failed to prepare Bluetooth',
        meta: {'error': error.toString()},
      );
      rethrow;
    }
  }

  @override
  Stream<List<ScannedDevice>> scanDevices() {
    try {
      return scanDevicesFn().handleError((Object error, StackTrace stackTrace) {
        _logger.error(
          '$_tag/scanDevices',
          'Failed to scan devices',
          meta: {'error': error.toString()},
        );
        Error.throwWithStackTrace(error, stackTrace);
      });
    } catch (error) {
      _logger.error(
        '$_tag/scanDevices',
        'Failed to scan devices',
        meta: {'error': error.toString()},
      );
      rethrow;
    }
  }

  @override
  Future<void> sendCommand(List<int> waveform) async {
    try {
      await sendCommandFn(waveform);
    } catch (error) {
      _logger.error(
        '$_tag/sendCommand',
        'Failed to send command',
        meta: {'pulseCount': waveform.length, 'error': error.toString()},
      );
      rethrow;
    }
  }

  @override
  Future<DeviceDetails> readDetails() async {
    try {
      return await readDetailsFn();
    } catch (error) {
      _logger.error(
        '$_tag/readDetails',
        'Failed to read device details',
        meta: {'error': error.toString()},
      );
      rethrow;
    }
  }

  @override
  Future<void> connect(String deviceId) async {
    try {
      await connectDeviceFn(deviceId);
    } catch (error) {
      _logger.error(
        '$_tag/connect',
        'Failed to connect device',
        meta: {'deviceId': deviceId, 'error': error.toString()},
      );
      rethrow;
    }
  }

  @override
  Future<void> disconnect() async {
    try {
      await disconnectDeviceFn();
    } catch (error) {
      _logger.error(
        '$_tag/disconnect',
        'Failed to disconnect device',
        meta: {'error': error.toString()},
      );
      rethrow;
    }
  }
}
