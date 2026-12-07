import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

/// Root of the Comelo-Shared copy pinned in `pubspec.yaml` (the directory
/// that contains `lib/`, `api/` and `data/`).
///
/// `Isolate.resolvePackageUri` is not supported by the `flutter test` runner,
/// so the package configuration of the app is read as a fallback.
Future<Directory> comeloSharedRoot() async {
  Uri? lib;
  try {
    lib = await Isolate.resolvePackageUri(Uri.parse('package:comelo_design/'));
  } on UnsupportedError {
    lib = await _resolveFromPackageConfig('comelo_design');
  }
  if (lib == null) {
    throw StateError('package:comelo_design is not resolvable');
  }
  return Directory.fromUri(lib).parent;
}

Future<Uri?> _resolveFromPackageConfig(String name) async {
  final file = File('.dart_tool/package_config.json');
  final config = jsonDecode(await file.readAsString()) as Map<String, Object?>;
  for (final entry in config['packages'] as List<Object?>) {
    final package = entry as Map<String, Object?>;
    if (package['name'] != name) continue;
    final root = file.absolute.uri.resolve(package['rootUri'] as String);
    final rootDir = root.path.endsWith('/') ? root : Uri.parse('$root/');
    return rootDir.resolve(package['packageUri'] as String? ?? '');
  }
  return null;
}

/// Names of the sync fixtures in `api/fixtures/sync/` of [root], without the
/// `.json` extension and without `fixture.schema.json`, sorted.
List<String> syncFixtureNames(Directory root) {
  final dir = Directory('${root.path}/api/fixtures/sync');
  return [
        for (final entity in dir.listSync())
          if (entity is File) entity.uri.pathSegments.last,
      ]
      .where((name) => name.endsWith('.json') && name != 'fixture.schema.json')
      .map((name) => name.substring(0, name.length - '.json'.length))
      .toList()
    ..sort();
}
