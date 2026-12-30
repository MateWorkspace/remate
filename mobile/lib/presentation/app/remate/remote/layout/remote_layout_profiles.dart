final class RemoteLayoutProfile {
  const RemoteLayoutProfile({
    this.sectionOrder = const [],
    this.controlOrder = const [],
  });

  final List<String> sectionOrder;
  final List<String> controlOrder;
}

const remoteLayoutProfiles = <String, RemoteLayoutProfile>{
  'COOLIX': RemoteLayoutProfile(
    controlOrder: [
      'power',
      'temperature',
      'mode',
      'fanSpeed',
      'verticalSwing',
      'sleep',
      'turbo',
      'clean',
      'light',
    ],
  ),
};
