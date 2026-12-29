/// Converts metadata to values that can safely be passed to jsonEncode.
Object? normalizeLogValue(Object? value) =>
    _normalize(value, Set<Object>.identity());

Object? _normalize(Object? value, Set<Object> ancestors) {
  if (value == null || value is String || value is bool || value is int) {
    return value;
  }
  if (value is double) return value.isFinite ? value : value.toString();
  if (value is DateTime) return value.toIso8601String();
  if (!ancestors.add(value)) return '[Circular]';

  try {
    if (value is Map) {
      return {
        for (final entry in value.entries)
          _describe(entry.key): _normalize(entry.value, ancestors),
      };
    }
    if (value is Iterable) {
      return [for (final item in value) _normalize(item, ancestors)];
    }
    return _normalize((value as dynamic).toJson(), ancestors);
  } on Object {
    return _describe(value);
  } finally {
    ancestors.remove(value);
  }
}

String _describe(Object? value) {
  try {
    return value.toString();
  } on Object {
    return '<unprintable ${value.runtimeType}>';
  }
}
