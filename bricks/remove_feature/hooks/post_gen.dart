import 'dart:io';
import 'package:mason/mason.dart';

// The inverse of create_feature's (and, for any screens added afterward,
// add_screen's) post_gen.dart. Rather than only removing the one route
// named after the feature itself, this discovers EVERY screen the
// feature contains by listing lib/features/<name>/presentation/*/ — each
// subfolder is one screen, whether it's the feature's original screen
// from create_feature or one added later via add_screen — and removes
// each one's route_names.dart/routes.dart wiring before deleting the
// whole feature directory (which makes cleaning up the feature's own
// barrel export moot — it goes away with the directory).
Future<void> run(HookContext context) async {
  final logger = context.logger;

  final featureFileName = context.vars['featureFileName'] as String;

  final libDir = Directory('${Directory.current.path}/lib');
  final featureDir = Directory('${libDir.path}/features/$featureFileName');
  final touchedFiles = <File>[];

  final screens = _discoverScreens(featureDir);
  if (screens.isEmpty) {
    logger.warn(
      '⚠️  No screens found under ${_rel(featureDir.path)}/presentation/ — '
      'only deleting the feature directory.',
    );
  }

  for (final screen in screens) {
    touchedFiles.addAll(
      _removeScreenRoutes(libDir, screen.className, screen.fileName, logger),
    );
    touchedFiles.addAll(
      _removeScreenImports(libDir, featureFileName, screen.fileName, logger),
    );
  }

  await _formatPaths(
    touchedFiles.map((f) => f.path).toSet().toList(),
    logger,
  );

  if (featureDir.existsSync()) {
    featureDir.deleteSync(recursive: true);
    logger.success('🗑️  Deleted: ${_rel(featureDir.path)}/');
  }

  logger.success('\n✅ "$featureFileName" feature removed.');
}

String _rel(String path) => path.replaceAll('\\', '/');

class _Screen {
  final String fileName;
  final String className;
  _Screen(this.fileName, this.className);
}

/// Lists `lib/features/<name>/presentation/*/` — each subfolder is one
/// screen (create_feature's own screen, or one add_screen added later).
List<_Screen> _discoverScreens(Directory featureDir) {
  final presentationDir = Directory('${featureDir.path}/presentation');
  if (!presentationDir.existsSync()) return const [];

  final screens = <_Screen>[];
  for (final entity in presentationDir.listSync()) {
    if (entity is! Directory) continue;
    final screenFileName = entity.path.split(RegExp(r'[\\/]')).last;
    if (screenFileName.isEmpty) continue;
    screens.add(_Screen(screenFileName, _toPascalCase(screenFileName)));
  }
  return screens;
}

// ------------------------------------------------------------------
// 🧩 REMOVE ONE SCREEN'S ROUTES (same shapes as remove_screen)
// ------------------------------------------------------------------
List<File> _removeScreenRoutes(
  Directory libDir,
  String screenClassName,
  String screenFileName,
  Logger logger,
) {
  final routesDir = Directory('${libDir.path}/routes');
  final touched = <File>[];

  final namesFile = File('${routesDir.path}/route_names.dart');
  if (namesFile.existsSync()) {
    final crlf = _RawFile(namesFile);
    final updated = _removeLineWithValue(crlf.content, screenFileName);
    if (updated != null) {
      crlf.content = updated;
      crlf.save();
      touched.add(namesFile);
    }
  }

  final routesFile = File('${routesDir.path}/routes.dart');
  if (routesFile.existsSync()) {
    final crlf = _RawFile(routesFile);
    final updated = _removeGetPageBlock(crlf.content, screenClassName);
    if (updated != null) {
      crlf.content = updated;
      crlf.save();
      touched.add(routesFile);
    }
  }

  if (touched.isNotEmpty) {
    logger.success('🧭 Removed routes for ${screenClassName}View');
  }
  return touched;
}

// ------------------------------------------------------------------
// 🧩 REMOVE ONE SCREEN'S IMPORTS FROM routes.dart
// ------------------------------------------------------------------
List<File> _removeScreenImports(
  Directory libDir,
  String featureFileName,
  String screenFileName,
  Logger logger,
) {
  final routesFile = File('${libDir.path}/routes/routes.dart');
  if (!routesFile.existsSync()) return const [];

  final viewImport =
      "import '../features/$featureFileName/presentation/$screenFileName/views/${screenFileName}_view.dart';";
  final bindingImport =
      "import '../features/$featureFileName/presentation/$screenFileName/dependencies/${screenFileName}_binding.dart';";

  final crlf = _RawFile(routesFile);
  var content = crlf.content;
  var changed = false;

  for (final importLine in [viewImport, bindingImport]) {
    final updated = _removeLineWithText(content, importLine);
    if (updated != null) {
      content = updated;
      changed = true;
    }
  }

  if (!changed) return const [];
  crlf.content = content;
  crlf.save();
  return [routesFile];
}

// ------------------------------------------------------------------
// 🧩 HELPER FUNCTIONS
// ------------------------------------------------------------------

String _toPascalCase(String text) => text
    .split('_')
    .map((w) => w.isEmpty ? '' : '${w[0].toUpperCase()}${w.substring(1).toLowerCase()}')
    .join('');

String? _removeLineWithValue(String content, String value) {
  final pattern = RegExp(
    "^[ \\t]*static const String \\w+ = '/${RegExp.escape(value)}';[ \\t]*\$\\r?\\n?",
    multiLine: true,
  );
  if (!pattern.hasMatch(content)) return null;
  return content.replaceFirst(pattern, '');
}

String? _removeLineWithText(String content, String text) {
  final pattern = RegExp(
    '^[ \\t]*${RegExp.escape(text)}[ \\t]*\$\\r?\\n?',
    multiLine: true,
  );
  if (!pattern.hasMatch(content)) return null;
  return content.replaceFirst(pattern, '');
}

String? _removeGetPageBlock(String content, String className) {
  final pattern = RegExp(
    r'[ \t]*GetPage\(\s*name:\s*RouteNames\.\w+,\s*page:\s*\(\)\s*=>\s*const\s*'
    '$className'
    r'View\(\),\s*binding:\s*'
    '$className'
    r'Binding\(\),\s*\),[ \t]*\r?\n',
  );
  final match = pattern.firstMatch(content);
  if (match == null) return null;
  return content.replaceRange(match.start, match.end, '');
}

class _RawFile {
  final File file;
  final bool _wasCrlf;
  String content;

  _RawFile(this.file)
    : _wasCrlf = file.readAsStringSync().contains('\r\n'),
      content = file.readAsStringSync().replaceAll('\r\n', '\n');

  void save() {
    file.writeAsStringSync(_wasCrlf ? content.replaceAll('\n', '\r\n') : content);
  }
}

Future<void> _formatPaths(List<String> paths, Logger logger) async {
  if (paths.isEmpty) return;

  final result = await Process.run('dart', [
    'format',
    ...paths,
  ], runInShell: true);

  if (result.exitCode == 0) {
    logger.success('🎨 Formatted updated files');
  } else {
    logger.warn('⚠️  dart format failed: ${result.stderr}');
  }
}
