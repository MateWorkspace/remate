import '../../../domain/contracts/remate/encoder.dart';
import '../../../domain/contracts/utility/logger.dart';
import '../../../domain/models/remate/protocol_view.dart';
import 'stateful/_index.dart' as stateful_codecs;
import 'stateless/_index.dart' as stateless_codecs;
import 'utils/validator.dart';

final class EncoderMapper implements Encoder {
  const EncoderMapper(this._logger);

  final Logger _logger;

  static const _tag = 'EncoderMapper';

  @override
  List<int> encodeStateless(ProtocolView protocol, String button) {
    try {
      validateStatelessButton(protocol, button);
      final codec = stateless_codecs.statelessCodecs[protocol.protocol.code];
      if (codec == null) {
        throw ArgumentError.value(
          protocol.protocol.code,
          'protocol',
          'Unknown stateless protocol code',
        );
      }
      return validateWaveform(codec(button));
    } catch (error) {
      _logger.error(
        '$_tag/encodeStateless',
        'Failed to encode button',
        meta: {
          'protocol': protocol.protocol.code,
          'button': button,
          'error': error.toString(),
        },
      );
      rethrow;
    }
  }

  @override
  List<int> encodeStateful(
    ProtocolView protocol,
    Map<String, Object?> targetState, [
    Map<String, Object?>? previousState,
  ]) {
    try {
      validateStateful(protocol, targetState, previousState);
      final codec = stateful_codecs.statefulCodecs[protocol.protocol.code];
      if (codec == null) {
        throw ArgumentError.value(
          protocol.protocol.code,
          'protocol',
          'Unknown stateful protocol code',
        );
      }
      return validateWaveform(codec(protocol, targetState, previousState));
    } catch (error) {
      _logger.error(
        '$_tag/encodeStateful',
        'Failed to encode state',
        meta: {
          'protocol': protocol.protocol.code,
          'stateKeys': targetState.keys.toList(),
          'previousStateKeys': previousState?.keys.toList(),
          'error': error.toString(),
        },
      );
      rethrow;
    }
  }
}
