extension StateInput on Map<String, Object?> {
  bool flag(String key) => _require<bool>(key);

  int flagBit(String key, {bool fallback = false}) {
    final value = this[key];
    if (value == null) return fallback ? 1 : 0;
    if (value is! bool) {
      throw ArgumentError.value(value, key, 'Expected a boolean');
    }
    return value ? 1 : 0;
  }

  int whole(String key) {
    final value = _require<num>(key);
    if (!value.isFinite || value != value.truncate()) {
      throw ArgumentError.value(value, key, 'Expected a whole number');
    }
    return value.toInt();
  }

  int choice(String key, Map<String, int> choices, {int? fallback}) {
    final value = this[key];
    if (value == null && fallback != null) return fallback;
    final code = choices[value];
    if (code == null) {
      throw ArgumentError.value(
        value,
        key,
        'Expected one of ${choices.keys.join(', ')}',
      );
    }
    return code;
  }

  int units(
    String key,
    int min,
    int max, {
    int step = 1,
    int scale = 1,
    int? fallback,
  }) {
    final value = this[key] ?? fallback;
    if (value is num && value.isFinite && value >= min && value <= max) {
      final scaled = (value - min) * scale;
      if (scaled % step == 0) return (value * scale).toInt();
    }
    throw ArgumentError.value(
      value,
      key,
      'Expected a value between $min and $max in increments of ${step / scale}',
    );
  }

  T _require<T>(String key) {
    final value = this[key];
    if (value is! T) {
      throw ArgumentError.value(value, key, 'Expected $T');
    }
    return value;
  }
}
