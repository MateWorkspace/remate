abstract interface class ProtocolStateCurrentRepository {
  Future<void> updateCurrentValues(
    int protocolId,
    Map<int, String?> currentValues,
  );
}
