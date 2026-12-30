import 'package:flutter/services.dart';

Future<Map<String, String>> loadMigrationQueries(AssetBundle bundle) async {
  final manifest = await AssetManifest.loadFromAssetBundle(bundle);
  final keys =
      manifest
          .listAssets()
          .where(
            (key) =>
                key.startsWith('database/migrations/') && key.endsWith('.sql'),
          )
          .toList()
        ..sort();
  final queries = <String, String>{};
  for (final key in keys) {
    final filename = key.split('/').last;
    queries[filename] = await bundle.loadString(key);
  }
  return queries;
}
