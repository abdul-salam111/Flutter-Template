import 'dart:io';
import 'package:mason/mason.dart';

Future<void> run(HookContext context) async {
  final logger = context.logger;

  final featureName = context.vars['feature_name'] as String;
  final screenName = context.vars['screen_name'] as String;
  final confirm = context.vars['confirm'] as bool? ?? false;

  final featureFileName = _toSnakeCase(featureName);
  final screenFileName = _toSnakeCase(screenName);
  final screenClassName = _toPascalCase(screenFileName);

  context.vars = {
    ...context.vars,
    'featureFileName': featureFileName,
    'screenFileName': screenFileName,
    'screenClassName': screenClassName,
  };

  final libDir = Directory('${Directory.current.path}/lib');
  final screenDir = Directory(
    '${libDir.path}/features/$featureFileName/presentation/$screenFileName',
  );

  if (!screenDir.existsSync()) {
    logger.err(
      '❌ ${screenDir.path} doesn\'t exist — nothing to remove. Check the '
      'feature/screen names (e.g. `mason make remove_screen --feature_name '
      'auth --screen_name forgot_password`).',
    );
    exit(1);
  }

  // Best-effort safety net: warn about anything OUTSIDE this screen's own
  // folder that still references it, so a confirmed deletion doesn't
  // silently leave a dangling import somewhere unexpected. Doesn't block
  // — `confirm` is the actual gate — just makes the blast radius visible
  // before it happens.
  //
  // Excludes the files post_gen.dart itself auto-cleans (route_names.dart,
  // routes.dart, the feature's own barrel export) — those aren't "manual
  // fixing", they're handled by this very brick a moment later.
  final autoFixedFiles = {
    'routes/route_names.dart',
    'routes/routes.dart',
    'features/$featureFileName/${featureFileName}_exports.dart',
  };

  final externalRefs = _findExternalReferences(
    libDir,
    'presentation/$screenFileName/',
    excludeDir: screenDir,
  ).where((path) => !autoFixedFiles.any((f) => path.endsWith(f))).toList();
  if (externalRefs.isNotEmpty) {
    logger.warn(
      '⚠️  These files reference presentation/$screenFileName/ and will '
      'need manual fixing after this screen is removed:',
    );
    for (final path in externalRefs) {
      logger.warn('   - $path');
    }
  }

  if (!confirm) {
    logger.err(
      '❌ Not deleting anything — pass --confirm to actually remove '
      '"$screenFileName" from the "$featureFileName" feature. This will '
      'delete:\n'
      '   lib/features/$featureFileName/presentation/$screenFileName/\n'
      'and remove its route_names.dart/routes.dart/barrel-export wiring.',
    );
    exit(1);
  }
}

// Matches add_screen's own case-conversion helpers exactly, so removal
// derives the same identifiers/paths that brick generated.
String _toPascalCase(String text) => text
    .split('_')
    .map((w) => w.isEmpty ? '' : '${w[0].toUpperCase()}${w.substring(1).toLowerCase()}')
    .join('');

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
