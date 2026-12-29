final class State {
  const State({
    required this.id,
    required this.code,
    required this.name,
    required this.type,
  }) : assert(type == 'boolean' || type == 'number' || type == 'options');

  factory State.fromMap(Map<String, Object?> map) => State(
    id: map['id'] as int,
    code: map['code'] as String,
    name: map['name'] as String,
    type: map['type'] as String,
  );

  final int id;
  final String code;
  final String name;
  final String type;

  Map<String, Object?> toMap() => {
    'id': id,
    'code': code,
    'name': name,
    'type': type,
  };
}
