import 'dart:io';
import 'package:mason/mason.dart';

Future<void> run(HookContext context) async {
  final logger = context.logger;

  final featureName =
      context.vars['feature_name'] ?? logger.prompt('Feature name:');
  final screenName =
      context.vars['screen_name'] ?? logger.prompt('New screen name:');

  final featureFileName = _toSnakeCase(featureName);
  final screenFileName = _toSnakeCase(screenName);
  final screenClassName = _toPascalCase(screenName);

  final libDir = Directory('${Directory.current.path}/lib');
  final featureDir = Directory('${libDir.path}/features/$featureFileName');

  if (!featureDir.existsSync()) {
    logger.err(
        '❌ Feature "$featureFileName" not found at lib/features/$featureFileName\n'
        '   Run: mason make create_feature -- page_name=$featureFileName');
    exit(1);
  }

  logger.info(
      '\n📦 Adding screen "$screenName" to feature "$featureName"\n');

  // 1. Create folder skeleton for the new screen
  final screenBase =
      '${featureDir.path}/presentation/$screenFileName';
  for (final sub in ['views', 'viewmodels', 'dependencies']) {
    Directory('$screenBase/$sub').createSync(recursive: true);
    logger.success(
        '📁 presentation/$screenFileName/$sub');
  }

  // 2. View
  _writeFile(
    '$screenBase/views/${screenFileName}_view.dart',
    _viewTemplate(screenClassName, screenFileName, featureFileName),
    logger,
    '  presentation/$screenFileName/views/${screenFileName}_view.dart',
  );

  // 3. ViewModel
  _writeFile(
    '$screenBase/viewmodels/${screenFileName}_viewmodel.dart',
    _viewmodelTemplate(screenClassName, screenFileName, featureFileName),
    logger,
    '  presentation/$screenFileName/viewmodels/${screenFileName}_viewmodel.dart',
  );

  // 4. Binding
  _writeFile(
    '$screenBase/dependencies/${screenFileName}_binding.dart',
    _bindingTemplate(screenClassName, screenFileName, featureFileName),
    logger,
    '  presentation/$screenFileName/dependencies/${screenFileName}_binding.dart',
  );

  // 5. Add screen exports to the feature barrel
  _updateFeatureExports(featureDir, featureFileName, screenFileName, logger);

  // 6. Add route
  final routesDir = Directory('${libDir.path}/routes');
  _updateRouteNames(
      File('${routesDir.path}/route_names.dart'), screenFileName, logger);
  _updateRoutesFile(
    File('${routesDir.path}/routes.dart'),
    featureFileName,
    screenFileName,
    screenClassName,
    logger,
  );

  logger.success(
      '\n✅ Screen $screenClassName added to $featureFileName feature!');
}

void _writeFile(String path, String content, Logger logger, String label) {
  File(path)
    ..createSync(recursive: true)
    ..writeAsStringSync(content);
  logger.success('🧱 $label');
}

// ---------------------------------------------------------------------------
// Screen templates
// Import depth from presentation/{screenName}/views|viewmodels|dependencies/
// → 3 levels up to reach the feature root where {feature}_exports.dart lives.
// ---------------------------------------------------------------------------

String _viewTemplate(
        String screenClassName, String screenFileName, String featureFileName) =>
    '''import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../../core/utils/utils_exports.dart';
import '../../../../../core/widgets/widgets_exports.dart';
import '../../../${featureFileName}_exports.dart';

class ${screenClassName}View extends GetView<${screenClassName}ViewModel> {
  const ${screenClassName}View({super.key});

  @override
  Widget build(BuildContext context) {
    return UnfocusWrapper(
      child: Scaffold(
        appBar: AppBar(title: const Text('$screenClassName')),
        body: Center(
          child: Obx(
            () => CustomButton(
              text: 'Perform Action',
              onPressed: controller.performAction,
              isLoading: controller.isLoading.value,
            ),
          ),
        ).withPadding(const EdgeInsets.all(16)),
      ),
    );
  }
}
''';

String _viewmodelTemplate(
        String screenClassName, String screenFileName, String featureFileName) =>
    '''import 'package:get/get.dart';
import '../../../${featureFileName}_exports.dart';

class ${screenClassName}ViewModel extends GetxController {
  final RxBool isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    // Initialize here
  }

  Future<void> performAction() async {
    // TODO: inject and call the relevant usecase via executeUseCase()
  }

  @override
  void onClose() {
    super.onClose();
  }
}
''';

String _bindingTemplate(
        String screenClassName, String screenFileName, String featureFileName) =>
    '''import 'package:get/get.dart';
import '../../../${featureFileName}_exports.dart';

class ${screenClassName}Binding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<${screenClassName}ViewModel>(
      () => ${screenClassName}ViewModel(),
    );
  }
}
''';

// ---------------------------------------------------------------------------
// Barrel update
// ---------------------------------------------------------------------------

void _updateFeatureExports(
  Directory featureDir,
  String featureFileName,
  String screenFileName,
  Logger logger,
) {
  final exportsFile =
      File('${featureDir.path}/${featureFileName}_exports.dart');

  if (!exportsFile.existsSync()) {
    logger.warn(
        '⚠️  ${featureFileName}_exports.dart not found — skipping barrel update.');
    return;
  }

  final content = exportsFile.readAsStringSync();
  final screenExports = '''
// Presentation — $screenFileName screen
export 'presentation/$screenFileName/dependencies/${screenFileName}_binding.dart';
export 'presentation/$screenFileName/viewmodels/${screenFileName}_viewmodel.dart';
export 'presentation/$screenFileName/views/${screenFileName}_view.dart';
''';

  if (content.contains('presentation/$screenFileName/')) {
    logger.warn(
        '⚠️  Screen "$screenFileName" already exported in ${featureFileName}_exports.dart');
    return;
  }

  exportsFile.writeAsStringSync(content + screenExports);
  logger.success(
      '📋 Updated: ${featureFileName}_exports.dart with $screenFileName screen');
}

// ---------------------------------------------------------------------------
// Route helpers
// ---------------------------------------------------------------------------

void _updateRouteNames(File namesFile, String screenFileName, Logger logger) {
  if (!namesFile.existsSync()) {
    logger.warn(
        '⚠️  route_names.dart not found — create it or run create_feature first.');
    return;
  }

  var content = namesFile.readAsStringSync();
  if (content.contains("String $screenFileName")) {
    logger.warn('⚠️  "$screenFileName" already exists in route_names.dart');
    return;
  }

  final closingBrace = content.lastIndexOf('}');
  content = '${content.substring(0, closingBrace)}'
      "  static const String $screenFileName = '/$screenFileName';\n"
      '${content.substring(closingBrace)}';
  namesFile.writeAsStringSync(content);
  logger.success('🧭 Added "$screenFileName" to route_names.dart');
}

void _updateRoutesFile(
  File routesFile,
  String featureFileName,
  String screenFileName,
  String screenClassName,
  Logger logger,
) {
  if (!routesFile.existsSync()) {
    logger.warn(
        '⚠️  routes.dart not found — create it or run create_feature first.');
    return;
  }

  final viewImport =
      "../features/$featureFileName/presentation/$screenFileName/views/${screenFileName}_view.dart";
  final bindingImport =
      "../features/$featureFileName/presentation/$screenFileName/dependencies/${screenFileName}_binding.dart";

  var content = routesFile.readAsStringSync();
  if (content.contains('${screenClassName}View()') ||
      content.contains('RouteNames.$screenFileName,')) {
    logger.warn('⚠️  Route "$screenFileName" already exists in routes.dart');
    return;
  }

  content = _addImport(content, "import '$viewImport';");
  content = _addImport(content, "import '$bindingImport';");

  final listRegex = RegExp(
      r'static\s+final\s+List<GetPage>\s+routes\s*=\s*\[',
      multiLine: true);
  final match = listRegex.firstMatch(content);
  if (match == null) {
    logger.err('❌ Could not find routes list in routes.dart');
    return;
  }

  final listStart = match.end;
  var depth = 1;
  var listEnd = listStart;
  for (var i = listStart; i < content.length; i++) {
    if (content[i] == '[') depth++;
    if (content[i] == ']') {
      depth--;
      if (depth == 0) {
        listEnd = i;
        break;
      }
    }
  }

  final newPage = '''
    GetPage(
      name: RouteNames.$screenFileName,
      page: () => const ${screenClassName}View(),
      binding: ${screenClassName}Binding(),
    ),''';

  final before = content.substring(0, listEnd).trimRight();
  final after = content.substring(listEnd);
  content = '$before\n$newPage\n  $after';
  routesFile.writeAsStringSync(content);
  logger.success('🧭 Added "$screenClassName" route to routes.dart');
}

String _addImport(String content, String importLine) {
  if (content.contains(importLine)) return content;
  final allImports =
      RegExp(r"^import '.*';", multiLine: true).allMatches(content);
  if (allImports.isEmpty) return '$importLine\n$content';
  final last = allImports.last;
  return '${content.substring(0, last.end)}\n$importLine${content.substring(last.end)}';
}

// ---------------------------------------------------------------------------
// String helpers
// ---------------------------------------------------------------------------

String _toPascalCase(String text) => text
    .split('_')
    .map((w) =>
        w.isEmpty ? '' : '${w[0].toUpperCase()}${w.substring(1).toLowerCase()}')
    .join('');

String _toSnakeCase(String text) => text
    .replaceAllMapped(
        RegExp(r'[A-Z]'), (m) => '_${m.group(0)!.toLowerCase()}')
    .replaceAll(RegExp(r'^_'), '');
