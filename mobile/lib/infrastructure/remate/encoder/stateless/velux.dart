List<int> encodeButton(String button) {
  return switch (button) {
    'automaticUp' || 'automaticDown' || 'stop' => throw UnsupportedError(
      'VELUX "$button" requires the motor set, motor selection mask, '
      'and device security code.',
    ),
    _ => throw UnsupportedError(
      'VELUX has no documented command for "$button".',
    ),
  };
}
