import 'dart:io';
import 'package:mason/mason.dart';

// ---------------------------------------------------------------------------
// add_constant
//
// Zero-prompt brick. Runs from the project root.
//
// What it does:
//   1. Scans every .dart file inside lib/features/**/presentation/
//   2. Extracts hardcoded multi-word string literals (human-readable text)
//   3. Generates a camelCase constant name for each unique string
//   4. Appends new `static const String` entries to AppConstants in
//      lib/core/constants/app_conts.dart
//   5. Replaces the original string literals with AppConstants.<name> in
//      every file that contained them
//   6. Adds the app_conts.dart import to each modified file if missing
//
// Strings that are intentionally skipped:
//   • Single-word strings (likely code identifiers / map keys)
//   • Strings with $-interpolation
//   • Strings containing :// (URLs) or package: (imports)
//   • Strings starting with / (route / file paths)
//   • Pure-number or pure-punctuation strings
//   • Strings shorter than 4 characters
//   • Already-extracted strings (already present in AppConstants)
// ---------------------------------------------------------------------------

void run(HookContext context) async {
  final logger = context.logger;
  final progress = logger.progress('Scanning presentation layer for hardcoded strings');

  try {
    if (!Directory('lib').existsSync()) {
      progress.fail('lib/ directory not found — run from project root');
      return;
    }

    final packageName = _readPackageName();
    if (packageName == null) {
      progress.fail('Could not read package name from pubspec.yaml');
      return;
    }

    // ── 1. Collect presentation-layer dart files ───────────────────────────
    final targetFiles = <File>[];
    await for (final entity in Directory('lib').list(recursive: true)) {
      if (entity is! File) continue;
      final rel = entity.path.replaceAll(r'\', '/');
      if (_shouldScan(rel)) targetFiles.add(entity);
    }

    if (targetFiles.isEmpty) {
      progress.complete('No presentation files found to scan');
      return;
    }

    // ── 2. Extract unique eligible strings ────────────────────────────────
    final allStrings = <String>{};
    for (final file in targetFiles) {
      allStrings.addAll(_extractStrings(file));
    }

    if (allStrings.isEmpty) {
      progress.complete('No eligible hardcoded strings found');
      return;
    }

    progress.complete('Found ${allStrings.length} unique string(s)');

    // ── 3. Read existing AppConstants ─────────────────────────────────────
    final constFile = File('lib/core/constants/app_conts.dart');
    var constContent = constFile.existsSync()
        ? constFile.readAsStringSync()
        : 'class AppConstants {\n}\n';

    final existingValues = _parseExistingValues(constContent);
    final usedNames = _parseExistingNames(constContent);

    // ── 4. Build value→name map for new strings only ──────────────────────
    final newConstants = <String, String>{}; // value → camelCase name
    for (final value in allStrings) {
      if (existingValues.contains(value)) continue;
      final name = _uniqueName(_generateName(value), usedNames);
      usedNames.add(name);
      newConstants[value] = name;
    }

    // Full map used for replacement (existing + new)
    final allConstants = <String, String>{
      ..._parseExistingMap(constContent),
      ...newConstants,
    };

    // ── 5. Append new constants to app_conts.dart ─────────────────────────
    if (newConstants.isNotEmpty) {
      final closingIdx = constContent.lastIndexOf('}');
      final before = constContent.substring(0, closingIdx).trimRight();
      final lines = newConstants.entries
          .map((e) => "  static const String ${e.value} = '${_esc(e.key)}';")
          .join('\n');
      constFile.writeAsStringSync('$before\n$lines\n}\n');
      logger.success('✓ Added ${newConstants.length} constant(s) to AppConstants');
    } else {
      logger.info('ℹ All strings already have constants — nothing added');
    }

    // ── 6. Replace literals in source files ───────────────────────────────
    var filesModified = 0;
    for (final file in targetFiles) {
      if (_replaceInFile(file, allConstants, packageName)) {
        logger.info('  ✓ ${file.path.replaceAll(r'\', '/')}');
        filesModified++;
      }
    }

    if (filesModified > 0) {
      logger.success('✓ Replaced strings in $filesModified file(s)');
    } else {
      logger.info('ℹ No replacements needed in source files');
    }
  } catch (e, st) {
    progress.fail('Error: $e');
    logger.err(st.toString());
  }
}

// ---------------------------------------------------------------------------
// File filter
// ---------------------------------------------------------------------------

bool _shouldScan(String rel) {
  if (!rel.endsWith('.dart')) return false;
  if (rel.endsWith('.g.dart') || rel.endsWith('.freezed.dart')) return false;
  if (rel.endsWith('_exports.dart')) return false;
  // Only presentation layers inside features
  return rel.contains('/features/') && rel.contains('/presentation/');
}

// ---------------------------------------------------------------------------
// String extraction
// ---------------------------------------------------------------------------

List<String> _extractStrings(File file) {
  final results = <String>[];
  for (final rawLine in file.readAsStringSync().split('\n')) {
    final line = rawLine.trim();
    // Skip whole-line imports, exports, and comments
    if (line.startsWith('import ') || line.startsWith('export ')) continue;
    if (line.startsWith('//') || line.startsWith('*') || line.startsWith('/*')) continue;

    // Single-quoted literals: '...'
    for (final m in RegExp(r"'((?:[^'\\]|\\.)*)'").allMatches(line)) {
      final raw = m.group(1)!;
      final value = _unescape(raw);
      if (_isEligible(value)) results.add(value);
    }
    // Double-quoted literals: "..."
    for (final m in RegExp(r'"((?:[^"\\]|\\.)*)"').allMatches(line)) {
      final raw = m.group(1)!;
      final value = _unescape(raw);
      if (_isEligible(value)) results.add(value);
    }
  }
  return results;
}

bool _isEligible(String s) {
  if (s.length < 2) return false;
  if (s.contains(r'$')) return false;        // string interpolation
  if (s.contains('://')) return false;       // URLs
  if (s.contains('package:')) return false;  // dart package paths
  if (s.startsWith('/')) return false;       // route / file paths
  if (RegExp(r'^[\d\s.\-+,]+$').hasMatch(s)) return false; // numbers/punctuation only

  // Multi-word strings (e.g. 'Enter your email') — always extract
  if (s.contains(' ')) return s.length >= 4;

  // Single-word strings: only extract if they start with an uppercase letter.
  // Uppercase start = display label / button text (e.g. 'Email', 'Password', 'SignIn').
  // Lowercase start = code identifier / map key (e.g. 'email', 'password') — skip.
  return s[0] == s[0].toUpperCase() && s[0] != s[0].toLowerCase();
}

// ---------------------------------------------------------------------------
// Constant name generation
// ---------------------------------------------------------------------------

/// Turns a display string into a camelCase identifier using the first 5 words.
/// Handles both spaced strings and PascalCase/camelCase single words.
/// e.g. "Enter your email address" → enterYourEmailAddress
///      "SignIn"                   → signIn
///      "Email"                    → email
String _generateName(String value) {
  // Split on spaces first, then further split PascalCase/camelCase tokens
  // so 'SignIn' → ['Sign', 'In'] and 'Email' → ['Email']
  final rawWords = value
      .replaceAll(RegExp(r"[^a-zA-Z0-9\s]"), ' ')
      .trim()
      .split(RegExp(r'\s+'))
      .where((w) => w.isNotEmpty)
      .expand(_splitCamelCase)
      .take(5)
      .toList();

  if (rawWords.isEmpty) return 'constant';
  return rawWords.first.toLowerCase() +
      rawWords
          .skip(1)
          .map((w) => w[0].toUpperCase() + w.substring(1).toLowerCase())
          .join('');
}

/// Splits a PascalCase or camelCase word into its component words.
/// e.g. 'SignIn' → ['Sign', 'In'], 'Email' → ['Email'], 'myVar' → ['my', 'Var']
List<String> _splitCamelCase(String word) {
  final result = <String>[];
  final buffer = StringBuffer();
  for (var i = 0; i < word.length; i++) {
    final ch = word[i];
    if (i > 0 && ch == ch.toUpperCase() && ch != ch.toLowerCase() && buffer.isNotEmpty) {
      result.add(buffer.toString());
      buffer.clear();
    }
    buffer.write(ch);
  }
  if (buffer.isNotEmpty) result.add(buffer.toString());
  return result.isEmpty ? [word] : result;
}

/// Appends a numeric suffix until the name is unique within [used].
String _uniqueName(String base, Set<String> used) {
  if (!used.contains(base)) return base;
  var i = 2;
  while (used.contains('$base$i')) {
    i++;
  }
  return '$base$i';
}

// ---------------------------------------------------------------------------
// AppConstants file parsing
// ---------------------------------------------------------------------------

Set<String> _parseExistingValues(String content) {
  final values = <String>{};
  for (final m in RegExp(r"static const \w+ \w+ = '((?:[^'\\]|\\.)*)';").allMatches(content)) {
    values.add(_unescape(m.group(1)!));
  }
  return values;
}

Set<String> _parseExistingNames(String content) {
  final names = <String>{};
  for (final m in RegExp(r'static const \w+ (\w+) =').allMatches(content)) {
    names.add(m.group(1)!);
  }
  return names;
}

/// Returns a value → name map for all constants already in the file.
Map<String, String> _parseExistingMap(String content) {
  final result = <String, String>{};
  for (final m
      in RegExp(r"static const \w+ (\w+) = '((?:[^'\\]|\\.)*)';").allMatches(content)) {
    result[_unescape(m.group(2)!)] = m.group(1)!;
  }
  return result;
}

// ---------------------------------------------------------------------------
// In-file replacement
// ---------------------------------------------------------------------------

bool _replaceInFile(
  File file,
  Map<String, String> constants,
  String packageName,
) {
  var content = file.readAsStringSync();
  var modified = false;

  for (final entry in constants.entries) {
    final value = entry.key;
    final name = entry.value;

    final singleForm = "'${_esc(value)}'"; // escaped single-quoted form
    final doubleForm = '"$value"';          // double-quoted form (no escaping needed)

    if (content.contains(singleForm)) {
      content = content.replaceAll(singleForm, 'AppConstants.$name');
      modified = true;
    }
    if (content.contains(doubleForm)) {
      content = content.replaceAll(doubleForm, 'AppConstants.$name');
      modified = true;
    }
  }

  if (!modified) return false;

  // Add the import if not already present
  final importLine = "import 'package:$packageName/core/constants/app_conts.dart';";
  if (!content.contains("core/constants/app_conts.dart'") &&
      !content.contains('core/constants/app_conts.dart"')) {
    final lines = content.split('\n');
    var lastImport = -1;
    for (var i = 0; i < lines.length; i++) {
      if (lines[i].trimLeft().startsWith('import ')) lastImport = i;
    }
    if (lastImport >= 0) {
      lines.insert(lastImport + 1, importLine);
    } else {
      lines.insert(0, importLine);
    }
    content = lines.join('\n');
  }

  file.writeAsStringSync(content);
  return true;
}

// ---------------------------------------------------------------------------
// Helpers
// ---------------------------------------------------------------------------

/// Escapes single quotes and backslashes for embedding in a single-quoted string.
String _esc(String s) => s.replaceAll(r'\', r'\\').replaceAll("'", r"\'");

/// Reverses common Dart escape sequences for comparison purposes.
String _unescape(String s) =>
    s.replaceAll(r"\'", "'").replaceAll(r'\"', '"').replaceAll(r'\\', r'\');

/// Reads the `name:` field from pubspec.yaml.
String? _readPackageName() {
  final pubspec = File('pubspec.yaml');
  if (!pubspec.existsSync()) return null;
  final match =
      RegExp(r'^name:\s*(\S+)', multiLine: true).firstMatch(pubspec.readAsStringSync());
  return match?.group(1);
}
