import '../../../domain/contracts/remate/device.dart';
import '../../../domain/contracts/utility/logger.dart';
import '../../../domain/models/remate/device_details.dart';

typedef IsConnectedFn = bool Function();
typedef SendCommandFn = Future<void> Function(List<int> waveform);
typedef ReadDetailsFn = Future<DeviceDetails> Function();

final class CallbackDevice implements Device {
  const CallbackDevice(
    this._logger, {
    required this.isConnectedFn,
    required this.sendCommandFn,
    required this.readDetailsFn,
  });

  final Logger _logger;
  final IsConnectedFn isConnectedFn;
  final SendCommandFn sendCommandFn;
  final ReadDetailsFn readDetailsFn;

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
}
