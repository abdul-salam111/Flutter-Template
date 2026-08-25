import 'dart:io';
import 'package:mason/mason.dart';

// The inverse of add_screen's post_gen.dart. This branch has no
// GENERATED_..._START/END markers — add_screen wires a new screen into
// route_names.dart/routes.dart/the feature's barrel export via literal
// substring matches and bracket-depth splicing, so removal mirrors that
// exact shape rather than relying on any anchor comment.
Future<void> run(HookContext context) async {
  final logger = context.logger;

  final featureFileName = context.vars['featureFileName'] as String;
  final screenFileName = context.vars['screenFileName'] as String;
  final screenClassName = context.vars['screenClassName'] as String;

  final libDir = Directory('${Directory.current.path}/lib');
  final touchedFiles = <File>[];

  touchedFiles.addAll(
    _removeScreenRoutes(libDir, screenClassName, screenFileName, logger),
  );
  touchedFiles.addAll(
    _removeScreenImports(
      libDir,
      featureFileName,
      screenFileName,
      logger,
    ),
  );
  touchedFiles.addAll(
    _removeScreenExports(libDir, featureFileName, screenFileName, logger),
  );

  await _formatPaths(
    touchedFiles.map((f) => f.path).toList(),
    logger,
  );

  final screenDir = Directory(
    '${libDir.path}/features/$featureFileName/presentation/$screenFileName',
  );
  if (screenDir.existsSync()) {
    screenDir.deleteSync(recursive: true);
    logger.success('🗑️  Deleted: ${_rel(screenDir.path)}');
  }

  logger.success('\n✅ $screenClassName screen removed.');
}

String _rel(String path) => path.replaceAll('\\', '/');

// ------------------------------------------------------------------
// 🧩 REMOVE FROM route_names.dart / routes.dart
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
      logger.success('🧭 Updated: lib/routes/route_names.dart');
    } else {
      logger.warn('⚠️  No route_names.dart entry found for "$screenFileName"');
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
      logger.success('🧭 Updated: lib/routes/routes.dart');
    } else {
      logger.warn(
        '⚠️  No routes.dart route found for ${screenClassName}View',
      );
    }
  }

  return touched;
}

// ------------------------------------------------------------------
// 🧩 REMOVE THE SCREEN'S IMPORTS FROM routes.dart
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
// 🧩 REMOVE FROM THE FEATURE'S BARREL EXPORT
// ------------------------------------------------------------------
List<File> _removeScreenExports(
  Directory libDir,
  String featureFileName,
  String screenFileName,
  Logger logger,
) {
  final exportsFile = File(
    '${libDir.path}/features/$featureFileName/${featureFileName}_exports.dart',
  );
  if (!exportsFile.existsSync()) return const [];

  // Exact block add_screen's _updateFeatureExports() appends — see
  // bricks/add_screen/hooks/post_gen.dart.
  final block =
      '\n// Presentation — $screenFileName screen\n'
      "export 'presentation/$screenFileName/dependencies/${screenFileName}_binding.dart';\n"
      "export 'presentation/$screenFileName/viewmodels/${screenFileName}_viewmodel.dart';\n"
      "export 'presentation/$screenFileName/views/${screenFileName}_view.dart';\n";

  final crlf = _RawFile(exportsFile);
  if (!crlf.content.contains(block)) {
    logger.warn(
      '⚠️  ${featureFileName}_exports.dart doesn\'t contain the expected '
      '"$screenFileName" export block — skipped (already removed, or '
      'hand-edited?).',
    );
    return const [];
  }

  crlf.content = crlf.content.replaceFirst(block, '');
  crlf.save();
  logger.success('🧱 Updated: ${featureFileName}_exports.dart');
  return [exportsFile];
}

// ------------------------------------------------------------------
// 🧩 HELPER FUNCTIONS
// ------------------------------------------------------------------

/// Removes a `static const String <ident> = '<value>';` line whose string
/// literal is exactly [value] (matched on the value, since that's the
/// stable anchor regardless of any future identifier-naming drift).
String? _removeLineWithValue(String content, String value) {
  final pattern = RegExp(
    "^[ \\t]*static const String \\w+ = '/${RegExp.escape(value)}';[ \\t]*\$\\r?\\n?",
    multiLine: true,
  );
  if (!pattern.hasMatch(content)) return null;
  return content.replaceFirst(pattern, '');
}

/// Removes the first line whose trimmed content exactly equals [text].
String? _removeLineWithText(String content, String text) {
  final pattern = RegExp(
    '^[ \\t]*${RegExp.escape(text)}[ \\t]*\$\\r?\\n?',
    multiLine: true,
  );
  if (!pattern.hasMatch(content)) return null;
  return content.replaceFirst(pattern, '');
}

/// Removes a `GetPage(...)` block whose builder constructs
/// `const <className>View()`, regardless of what its `name` route
/// constant is called — mirrors add_screen's own generated shape:
/// ```
///     GetPage(
///       name: RouteNames.x,
///       page: () => const XView(),
///       binding: XBinding(),
///     ),
/// ```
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

/// Reads a file, normalizing CRLF to LF so plain string/regex anchors
/// match regardless of the working tree's line-ending style, then
/// converts back to the file's original line ending on [save].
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

/// Runs `dart format` on every file this hook modified (never on deleted
/// paths — those no longer exist by the time this runs).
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
