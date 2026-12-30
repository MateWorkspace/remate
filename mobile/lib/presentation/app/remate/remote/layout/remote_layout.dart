enum RemoteControlKind {
  power,
  stateToggle,
  stateAction,
  stateOptions,
  stateNumber,
  button,
}

final class RemoteControlSpec {
  const RemoteControlSpec({
    required this.kind,
    required this.key,
    required this.label,
    this.value,
    this.options = const [],
    this.minimum,
    this.maximum,
    this.step,
    this.unit,
  });

  final RemoteControlKind kind;
  final String key;
  final String label;
  final Object? value;
  final List<Object?> options;
  final double? minimum;
  final double? maximum;
  final double? step;
  final String? unit;
}

final class RemoteSectionSpec {
  const RemoteSectionSpec({
    required this.title,
    required this.controls,
    this.primary = false,
  });

  final String title;
  final List<RemoteControlSpec> controls;
  final bool primary;
}

final class RemoteLayoutSpec {
  const RemoteLayoutSpec({required this.sections});

  final List<RemoteSectionSpec> sections;
}
