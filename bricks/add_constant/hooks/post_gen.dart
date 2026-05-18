import 'dart:io';
import 'package:mason/mason.dart';

// ---------------------------------------------------------------------------
// add_constant
//
// Appends a static const String to AppConstants in:
//   lib/core/constants/app_conts.dart
//
// Input vars:
//   constant_name  — snake_case identifier (e.g. welcome_title)
//   constant_value — the string value      (e.g. Welcome to MyApp)
//
// The name is converted to camelCase before insertion.
// Duplicate names are detected and rejected.
// ---------------------------------------------------------------------------

void run(HookContext context) {
  final logger = context.logger;

  final rawName = (context.vars['constant_name'] as String).trim();
  final value = (context.vars['constant_value'] as String).trim();

  if (rawName.isEmpty) {
    logger.err('constant_name must not be empty');
    return;
  }
  if (value.isEmpty) {
    logger.err('constant_value must not be empty');
    return;
  }

  final camelName = _toCamelCase(rawName);
  final escapedValue = value.replaceAll(r'\', r'\\').replaceAll("'", r"\'");
  final constLine = "  static const String $camelName = '$escapedValue';";

  final constFile = File('lib/core/constants/app_conts.dart');
  if (!constFile.existsSync()) {
    logger.err('lib/core/constants/app_conts.dart not found — are you in the project root?');
    return;
  }

  var content = constFile.readAsStringSync();

  // Guard: already exists
  if (RegExp(r'\b' + RegExp.escape(camelName) + r'\s*=').hasMatch(content)) {
    logger.warn('⚠ AppConstants.$camelName already exists — skipped');
    return;
  }

  // Insert before the last closing brace of the class
  final closingIdx = content.lastIndexOf('}');
  if (closingIdx == -1) {
    logger.err('Could not find closing "}" in app_conts.dart');
    return;
  }

  // Ensure there is a blank line between any existing content and the new line
  final before = content.substring(0, closingIdx).trimRight();
  final newContent = '$before\n$constLine\n}\n';

  constFile.writeAsStringSync(newContent);

  logger.success("✓ Added: AppConstants.$camelName = '$value'");
  logger.info("  Use it as: AppConstants.$camelName");
}

// ---------------------------------------------------------------------------
// Helpers
// ---------------------------------------------------------------------------

/// Converts snake_case (or kebab-case) to camelCase.
/// Examples:
///   welcome_title  → welcomeTitle
///   login_btn      → loginBtn
///   app            → app
String _toCamelCase(String input) {
  final parts = input.split(RegExp(r'[_\-\s]+'));
  if (parts.isEmpty) return input;
  return parts.first.toLowerCase() +
      parts
          .skip(1)
          .map((w) => w.isEmpty ? '' : w[0].toUpperCase() + w.substring(1).toLowerCase())
          .join('');
}
