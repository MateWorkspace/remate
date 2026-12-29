import 'dart:convert';

import '../../../domain/contracts/remate/device.dart' as contract;
import '../../../domain/contracts/remate/encoder.dart';
import '../../../domain/contracts/repository/protocol.dart';
import '../../../domain/contracts/utility/logger.dart';
import '../../../domain/models/remate/device_details.dart';
import '../../../domain/models/remate/protocol_view.dart';
import '../../../domain/usecases/remate/device.dart' as usecase;

final class DeviceUsecase implements usecase.Device {
  const DeviceUsecase({
    required this.logger,
    required this.protocolRepository,
    required this.encoder,
    required this.device,
  });

  final Logger logger;
  final ProtocolRepository protocolRepository;
  final Encoder encoder;
  final contract.Device device;

  static const _tag = 'DeviceUsecase';

  @override
  bool isConnected() {
    try {
      return device.isConnected();
    } catch (error) {
      logger.error(
        '$_tag/isConnected',
        'Failed to check device connection',
        meta: {'error': error.toString()},
      );
      rethrow;
    }
  }

  @override
  Future<DeviceDetails> readDetails() async {
    try {
      return await device.readDetails();
    } catch (error) {
      logger.error(
        '$_tag/readDetails',
        'Failed to read device details',
        meta: {'error': error.toString()},
      );
      rethrow;
    }
  }

  @override
  Future<void> sendStatelessCommand(int protocolId, String button) async {
    try {
      final protocol = await _readProtocolView(protocolId);
      final waveform = encoder.encodeStateless(protocol, button);
      await device.sendCommand(waveform);
    } catch (error) {
      logger.error(
        '$_tag/sendStatelessCommand',
        'Failed to send stateless command',
        meta: {
          'protocolId': protocolId,
          'button': button,
          'error': error.toString(),
        },
      );
      rethrow;
    }
  }

  @override
  Future<void> sendStatefulCommand(
    int protocolId,
    Map<String, Object?> targetState,
  ) async {
    try {
      final protocol = await _readProtocolView(protocolId);
      final previousState = _buildPreviousState(protocol);
      final waveform = encoder.encodeStateful(
        protocol,
        targetState,
        previousState,
      );
      await device.sendCommand(waveform);
    } catch (error) {
      logger.error(
        '$_tag/sendStatefulCommand',
        'Failed to send stateful command',
        meta: {
          'protocolId': protocolId,
          'targetStateKeys': targetState.keys.toList(),
          'error': error.toString(),
        },
      );
      rethrow;
    }
  }

  Future<ProtocolView> _readProtocolView(int protocolId) async {
    final protocol = await protocolRepository.readView(protocolId);
    if (protocol == null) {
      throw StateError('Protocol $protocolId was not found.');
    }
    return protocol;
  }

  Map<String, Object?> _buildPreviousState(ProtocolView protocol) {
    final previousState = <String, Object?>{};
    for (final entry in protocol.states) {
      final raw =
          entry.protocolState.currentValue ?? entry.protocolState.defaultValue;
      if (raw == null) continue;
      previousState[entry.state.code] = jsonDecode(raw);
    }
    return previousState;
  }
}
