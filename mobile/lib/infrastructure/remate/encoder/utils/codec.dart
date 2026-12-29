import '../../../../domain/models/remate/protocol_view.dart';

typedef StatelessEncoder = List<int> Function(String button);

typedef StatefulEncoder = List<int> Function(
  ProtocolView protocol,
  Map<String, Object?> target,
  Map<String, Object?>? previous,
);
