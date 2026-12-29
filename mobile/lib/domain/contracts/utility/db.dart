abstract interface class Db {
  Future<List<Map<String, Object?>>> query(
    String sql, [
    List<Object?> parameters = const [],
  ]);
  Future<int> execute(String sql, [List<Object?> parameters = const []]);
  Future<T> tx<T>(Future<T> Function(Db tx) action);
}
