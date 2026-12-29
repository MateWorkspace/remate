final class Protocol {
  const Protocol({
    required this.id,
    required this.code,
    required this.name,
    required this.description,
    required this.statefulness,
  }) : assert(statefulness == 'stateful' || statefulness == 'stateless');

  factory Protocol.fromMap(Map<String, Object?> map) => Protocol(
    id: map['id'] as int,
    code: map['code'] as String,
    name: map['name'] as String,
    description: map['description'] as String,
    statefulness: map['statefulness'] as String,
  );

  final int id;
  final String code;
  final String name;
  final String description;
  final String statefulness;

  Map<String, Object?> toMap() => {
    'id': id,
    'code': code,
    'name': name,
    'description': description,
    'statefulness': statefulness,
  };
}
