final class Button {
  const Button({required this.id, required this.code, required this.name});

  factory Button.fromMap(Map<String, Object?> map) => Button(
    id: map['id'] as int,
    code: map['code'] as String,
    name: map['name'] as String,
  );

  final int id;
  final String code;
  final String name;

  Map<String, Object?> toMap() => {'id': id, 'code': code, 'name': name};
}
