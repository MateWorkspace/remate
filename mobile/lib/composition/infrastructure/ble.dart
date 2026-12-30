import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';

import '../../domain/contracts/utility/logger.dart';
import '../../domain/models/remate/device_details.dart';
import '../../domain/models/remate/scanned_device.dart';

final _serviceUuid = Guid('72656d61-7465-426c-8000-000000000000');
final _commandCharacteristicUuid = Guid('72656d61-7465-426c-8000-000000000001');
final _deviceInfoCharacteristicUuid = Guid(
  '72656d61-7465-426c-8000-000000000002',
);
const _remateNamePrefix = 'remate-';
const _protocolVersion = 1;
const _maxPulses = 4096;
const _maxTotalSize = _maxPulses * 4;

/// Builds the BLE write sequence described in docs/technical/ble/protocol.md.
({List<int> header, List<List<int>> chunks}) buildWaveformTransfer(
  List<int> waveform, {
  required int maxWritePayload,
}) {
  if (waveform.isEmpty) {
    throw ArgumentError.value(waveform, 'waveform', 'Expected pulses');
  }
  if (waveform.length > _maxPulses) {
    throw ArgumentError.value(
      waveform.length,
      'waveform',
      'At most $_maxPulses pulses are allowed',
    );
  }
  if (maxWritePayload < 16) {
    throw ArgumentError.value(
      maxWritePayload,
      'maxWritePayload',
      'ATT payload must fit the 16-byte header',
    );
  }

  final payload = <int>[];
  for (final duration in waveform) {
    if (duration <= 0 || duration > 0xFFFFFFFF) {
      throw ArgumentError.value(duration, 'waveform', 'Invalid duration');
    }
    payload.addAll([
      duration & 0xFF,
      (duration >> 8) & 0xFF,
      (duration >> 16) & 0xFF,
      (duration >> 24) & 0xFF,
    ]);
  }
  if (payload.length > _maxTotalSize) {
    throw ArgumentError.value(
      payload.length,
      'waveform',
      'Waveform exceeds $_maxTotalSize bytes',
    );
  }

  final chunkSize = maxWritePayload.clamp(1, 0xFFFF);
  final chunkCount = (payload.length + chunkSize - 1) ~/ chunkSize;
  final checksum = crc32(payload);

  final header = <int>[
    0x52,
    0x4D,
    _protocolVersion,
    0x00,
    chunkCount & 0xFF,
    (chunkCount >> 8) & 0xFF,
    chunkSize & 0xFF,
    (chunkSize >> 8) & 0xFF,
    payload.length & 0xFF,
    (payload.length >> 8) & 0xFF,
    (payload.length >> 16) & 0xFF,
    (payload.length >> 24) & 0xFF,
    checksum & 0xFF,
    (checksum >> 8) & 0xFF,
    (checksum >> 16) & 0xFF,
    (checksum >> 24) & 0xFF,
  ];

  final chunks = <List<int>>[];
  for (var offset = 0; offset < payload.length; offset += chunkSize) {
    final end = offset + chunkSize < payload.length
        ? offset + chunkSize
        : payload.length;
    chunks.add(payload.sublist(offset, end));
  }
  return (header: header, chunks: chunks);
}

/// CRC-32/ISO-HDLC (IEEE 802.3 / zlib).
int crc32(List<int> bytes) {
  var crc = 0xFFFFFFFF;
  for (final byte in bytes) {
    crc ^= byte & 0xFF;
    for (var bit = 0; bit < 8; bit++) {
      crc = (crc & 1) != 0 ? (crc >> 1) ^ 0xEDB88320 : crc >> 1;
    }
  }
  return (crc ^ 0xFFFFFFFF) & 0xFFFFFFFF;
}

DeviceDetails parseDeviceDetails(List<int> bytes) {
  if (bytes.length != 10) {
    throw StateError(
      'Device info characteristic must return 10 bytes, got ${bytes.length}.',
    );
  }
  final protocolVersion = bytes[0];
  if (protocolVersion != _protocolVersion) {
    throw UnsupportedError(
      'Unsupported Remate BLE protocol version $protocolVersion.',
    );
  }
  final major = bytes[1];
  final minor = bytes[2];
  final patch = bytes[3];
  final mac = bytes
      .sublist(4, 10)
      .map((byte) => byte.toRadixString(16).padLeft(2, '0').toUpperCase())
      .join(':');
  return DeviceDetails(
    protocolVersion: protocolVersion,
    firmwareVersion: '$major.$minor.$patch',
    hardwareMac: mac,
  );
}

final class BleService {
  BleService(this._logger);

  final Logger _logger;

  BluetoothDevice? _device;
  BluetoothCharacteristic? _commandCharacteristic;
  BluetoothCharacteristic? _deviceInfoCharacteristic;
  StreamSubscription<BluetoothConnectionState>? _connectionSubscription;
  int _attPayload = 20;
  bool _connected = false;
  Future<void> _writeQueue = Future<void>.value();

  static const _tag = 'BleService';

  Future<void> prepareBluetooth() async {
    if (!await FlutterBluePlus.isSupported) {
      throw StateError('Bluetooth Low Energy is not supported on this device.');
    }
    if (FlutterBluePlus.adapterStateNow == BluetoothAdapterState.on) {
      return;
    }
    if (!kIsWeb && Platform.isAndroid) {
      await FlutterBluePlus.turnOn();
    }
    final state = await FlutterBluePlus.adapterState
        .where((value) => value != BluetoothAdapterState.unknown)
        .first
        .timeout(
          const Duration(seconds: 10),
          onTimeout: () => BluetoothAdapterState.unknown,
        );
    if (state != BluetoothAdapterState.on) {
      throw StateError('Bluetooth is turned off or permission was denied.');
    }
  }

  bool isConnected() => _connected && (_device?.isConnected ?? false);

  Stream<List<ScannedDevice>> scanDevices() {
    late StreamController<List<ScannedDevice>> controller;
    StreamSubscription<List<ScanResult>>? subscription;
    controller = StreamController<List<ScannedDevice>>(
      onListen: () async {
        try {
          await prepareBluetooth();
          if (controller.isClosed) return;
          subscription = FlutterBluePlus.onScanResults.listen(
            (results) {
              final devicesById = <String, ScannedDevice>{};
              for (final result in results) {
                final name = result.advertisementData.advName;
                if (!name.startsWith(_remateNamePrefix)) continue;
                devicesById[result.device.remoteId.str] = ScannedDevice(
                  id: result.device.remoteId.str,
                  name: name,
                );
              }
              if (!controller.isClosed) {
                controller.add(devicesById.values.toList());
              }
            },
            onError: (Object error, StackTrace stackTrace) {
              if (!controller.isClosed) {
                controller.addError(error, stackTrace);
              }
            },
          );
          await FlutterBluePlus.startScan(continuousUpdates: true);
        } catch (error, stackTrace) {
          if (!controller.isClosed) {
            controller.addError(error, stackTrace);
          }
        }
      },
      onCancel: () async {
        await subscription?.cancel();
        try {
          await FlutterBluePlus.stopScan();
        } catch (error) {
          _logger.warn(
            '$_tag/scanDevices',
            'Failed to stop scan',
            meta: {'error': error.toString()},
          );
        }
      },
    );
    return controller.stream;
  }

  Future<void> connect(String deviceId) async {
    await FlutterBluePlus.stopScan();
    await _connectionSubscription?.cancel();
    _connectionSubscription = null;
    _clearConnection();

    final device = BluetoothDevice.fromId(deviceId);
    _device = device;

    try {
      await device.connect(
        license: License.nonprofit,
        timeout: const Duration(seconds: 15),
      );
      final services = await device.discoverServices();
      BluetoothService? service;
      for (final candidate in services) {
        if (candidate.serviceUuid == _serviceUuid) {
          service = candidate;
          break;
        }
      }
      if (service == null) {
        throw StateError('Remate BLE service was not found.');
      }
      BluetoothCharacteristic? command;
      BluetoothCharacteristic? info;
      for (final characteristic in service.characteristics) {
        if (characteristic.characteristicUuid == _commandCharacteristicUuid) {
          command = characteristic;
        } else if (characteristic.characteristicUuid ==
            _deviceInfoCharacteristicUuid) {
          info = characteristic;
        }
      }
      if (command == null || info == null) {
        throw StateError('Remate BLE characteristics were not found.');
      }
      _commandCharacteristic = command;
      _deviceInfoCharacteristic = info;
      _attPayload = device.mtuNow - 3;
      if (_attPayload < 20) _attPayload = 20;
      _connected = true;
      _connectionSubscription = device.connectionState.listen((state) {
        if (state == BluetoothConnectionState.disconnected &&
            _device?.remoteId == device.remoteId) {
          _clearConnection();
        }
      });
    } catch (error) {
      await _connectionSubscription?.cancel();
      _connectionSubscription = null;
      _clearConnection();
      rethrow;
    }
  }

  Future<void> disconnect() async {
    final device = _device;
    await _connectionSubscription?.cancel();
    _connectionSubscription = null;
    _clearConnection();

    if (device == null) return;
    try {
      await device.disconnect();
    } catch (error) {
      _logger.error(
        '$_tag/disconnect',
        'Failed to disconnect device',
        meta: {'error': error.toString()},
      );
      rethrow;
    }
  }

  Future<void> sendCommand(List<int> waveform) {
    final result = _writeQueue.then((_) => _sendCommand(waveform));
    _writeQueue = result.then<void>((_) {}, onError: (_, _) {});
    return result;
  }

  Future<void> _sendCommand(List<int> waveform) async {
    final characteristic = _commandCharacteristic;
    if (characteristic == null || !isConnected()) {
      throw StateError('No remate device is connected.');
    }
    final transfer = buildWaveformTransfer(
      waveform,
      maxWritePayload: _attPayload,
    );
    await characteristic.write(
      transfer.header,
      withoutResponse: false,
      timeout: 5,
    );
    for (final chunk in transfer.chunks) {
      await characteristic.write(chunk, withoutResponse: false, timeout: 5);
    }
  }

  Future<DeviceDetails> readDetails() async {
    final characteristic = _deviceInfoCharacteristic;
    if (characteristic == null || !isConnected()) {
      throw StateError('No remate device is connected.');
    }
    final bytes = await characteristic.read(timeout: 5);
    return parseDeviceDetails(bytes);
  }

  void _clearConnection() {
    _connected = false;
    _device = null;
    _commandCharacteristic = null;
    _deviceInfoCharacteristic = null;
    _attPayload = 20;
  }
}
