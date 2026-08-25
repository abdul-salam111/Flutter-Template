import 'dart:io';
import 'package:mason/mason.dart';

Future<void> run(HookContext context) async {
  final logger = context.logger;

  final featureName = context.vars['feature_name'] as String;
  final confirm = context.vars['confirm'] as bool? ?? false;

  final fileName = _toSnakeCase(featureName);
  context.vars = {...context.vars, 'featureFileName': fileName};

  final libDir = Directory('${Directory.current.path}/lib');
  final featureDir = Directory('${libDir.path}/features/$fileName');

  if (!featureDir.existsSync()) {
    logger.err('❌ lib/features/$fileName doesn\'t exist — nothing to remove.');
    exit(1);
  }

  // Best-effort safety net: warn about anything OUTSIDE this feature's own
  // folder that still references it, so a confirmed deletion doesn't
  // silently leave a dangling import somewhere unexpected. Doesn't block
  // — `confirm` is the actual gate — just makes the blast radius visible
  // before it happens.
  //
  // Excludes route_names.dart/routes.dart — those aren't "manual fixing",
  // they're handled by this very brick a moment later.
  const autoFixedFiles = {'routes/route_names.dart', 'routes/routes.dart'};

  final externalRefs = _findExternalReferences(
    libDir,
    'features/$fileName/',
    excludeDir: featureDir,
  ).where((path) => !autoFixedFiles.any((f) => path.endsWith(f))).toList();
  if (externalRefs.isNotEmpty) {
    logger.warn(
      '⚠️  These files reference features/$fileName/ and will need manual '
      'fixing after this feature is removed:',
    );
    for (final path in externalRefs) {
      logger.warn('   - $path');
    }
  }

  if (!confirm) {
    logger.err(
      '❌ Not deleting anything — pass --confirm to actually remove the '
      '"$fileName" feature. This will delete lib/features/$fileName/ '
      '(every screen it contains) and all of its route_names.dart/'
      'routes.dart wiring.',
    );
    exit(1);
  }
}

String _toSnakeCase(String text) => text
    .replaceAllMapped(RegExp(r'[A-Z]'), (m) => '_${m.group(0)!.toLowerCase()}')
    .replaceAll(RegExp(r'^_'), '');

/// Scans every .dart file under [libDir] (except [excludeDir]) for a
/// literal occurrence of [needle], returning the relative paths of any
/// that contain it.
List<String> _findExternalReferences(
  Directory libDir,
  String needle,
  {required Directory excludeDir}
) {
  final matches = <String>[];
  final excludePath = excludeDir.absolute.path;

  for (final entity in libDir.listSync(recursive: true)) {
    if (entity is! File || !entity.path.endsWith('.dart')) continue;
    if (entity.absolute.path.startsWith(excludePath)) continue;

    final content = entity.readAsStringSync();
    if (content.contains(needle)) {
      matches.add(entity.path.replaceAll('\\', '/'));
    }
  }
  return matches;
}
