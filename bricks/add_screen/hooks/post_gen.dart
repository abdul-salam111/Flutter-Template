import 'dart:io';
import 'package:mason/mason.dart';

// ---------------------------------------------------------------------------
// add_screen
//
// TWO MODES — determined automatically by whether the feature already exists:
//
// ① New feature (no data/ or domain/ folder):
//     → Presentation only (views + Riverpod controller).
//     → Import depth: feature barrel = '../../', core = '../../../../'
//
// ② Existing feature (has data/ or domain/ folder):
//     → Full clean-arch: adds datasource method, repository method,
//       creates usecase, wires it into the feature's `<feature>_providers.dart`.
//     → Import depth depends on whether featureName == screenName (flat)
//       or featureName != screenName (per-screen subfolder).
//
// Flat  (featureName == screenName): presentation/providers/   presentation/views/
// Nested (featureName != screenName): presentation/{s}/providers/  presentation/{s}/views/
//
// TWO SHAPES — chosen via `state_management` (see CLAUDE.md §5 "Screen
// controller"):
//   'form'  — fields + one async `submission` (SignInFormState shape).
//   'async' — the entire state IS one async value; `build()` fetches it
//             (SplashController shape). No separate `_state.dart` file.
// ---------------------------------------------------------------------------

Future<void> run(HookContext context) async {
  final logger = context.logger;

  final featureName = (context.vars['feature_name'] as String).trim();
  final screenName = (context.vars['screen_name'] as String).trim();
  final stateManagement = context.vars['state_management'] as String;

  final featureClass = _toPascalCase(featureName);
  final featureFile = _toSnakeCase(featureName);
  final screenClass = _toPascalCase(screenName);
  final screenFile = _toSnakeCase(screenName);
  final methodName = _toCamelCase(screenFile);

  logger.info('\n🚀 Adding screen "$screenName" to feature "$featureName"');
  logger.info('   Screen shape: $stateManagement');

  // ── Guard: lib/ must exist ────────────────────────────────────────────────
  final libDir = Directory('lib');
  if (!libDir.existsSync()) {
    logger.err('lib/ directory not found. Run this from your Flutter project root.');
    return;
  }

  // ── Guard: reject reserved folder names ──────────────────────────────────
  const reservedNames = [
    'features', 'lib', 'core', 'routes', 'presentation', 'providers', 'views',
  ];
  if (reservedNames.contains(featureFile)) {
    logger.err(
      '❌ "$featureName" is not a valid feature name.\n'
      '   Enter the name of your new feature, e.g. profile, orders, inventory.\n'
      '   The brick places it inside lib/features/ automatically.',
    );
    return;
  }

  // ── Feature: create scaffold if it doesn't exist ─────────────────────────
  final featureDir = Directory('${libDir.path}/features/$featureFile');
  final bool isNewFeature = !featureDir.existsSync();

  if (isNewFeature) {
    featureDir.createSync(recursive: true);
    logger.info('📁 Created new feature: lib/features/$featureFile/');
    final barrelFile = File('${featureDir.path}/${featureFile}_exports.dart');
    barrelFile
      ..createSync(recursive: true)
      ..writeAsStringSync('// $featureClass feature exports\n');
    logger.success('📦 Created: lib/features/$featureFile/${featureFile}_exports.dart');
  }

  // ── Mode: full clean-arch only for existing features ─────────────────────
  final bool hasDataLayer =
      !isNewFeature &&
      (Directory('${featureDir.path}/data').existsSync() ||
       Directory('${featureDir.path}/domain').existsSync());

  logger.info(
    hasDataLayer
        ? '   Mode: full clean-arch (existing feature with data/domain layer)\n'
        : '   Mode: presentation only\n',
  );

  // ── Layout: flat vs per-screen subfolder ──────────────────────────────────
  final bool useScreenFolder = featureFile != screenFile;
  final presentationDir = Directory('${featureDir.path}/presentation');
  final screenBaseDir = useScreenFolder
      ? Directory('${presentationDir.path}/$screenFile')
      : presentationDir;

  final featureBarrelPrefix = useScreenFolder ? '../../../' : '../../';
  final corePrefix = useScreenFolder ? '../../../../../' : '../../../../';

  // ── Guard: screen must not already exist ──────────────────────────────────
  final viewFile = File('${screenBaseDir.path}/views/${screenFile}_view.dart');
  if (viewFile.existsSync()) {
    logger.err('Screen "$screenFile" already exists. Delete it first or choose a different name.');
    return;
  }

  // ── Create directories ────────────────────────────────────────────────────
  for (final path in [
    '${screenBaseDir.path}/providers',
    '${screenBaseDir.path}/views',
  ]) {
    Directory(path).createSync(recursive: true);
  }

  // ── Generate presentation files ───────────────────────────────────────────
  _createProviderFiles(
    featureFile, screenClass, screenFile, screenBaseDir,
    featureBarrelPrefix, corePrefix, hasDataLayer, methodName,
    stateManagement, logger,
  );

  _createViewFile(
    featureFile, screenClass, screenFile, screenBaseDir,
    featureBarrelPrefix, corePrefix, stateManagement, logger,
  );

  // ── Generate data/domain layer (existing features only) ───────────────────
  if (hasDataLayer) {
    _createEntity(featureDir, featureFile, screenFile, screenClass, logger);
    _addApiEndpoint(libDir, featureFile, screenFile, methodName, logger);
    _addDatasourceMethod(featureDir, featureFile, featureClass, screenFile, screenClass, methodName, logger);
    _addRepositoryMethod(featureDir, featureFile, featureClass, screenFile, screenClass, methodName, logger);
    _createUsecase(featureDir, featureFile, featureClass, screenFile, screenClass, methodName, logger);
  }

  // ── Update project files ──────────────────────────────────────────────────
  _updateFeatureBarrel(
    featureDir, featureFile, screenFile, stateManagement,
    useScreenFolder, hasDataLayer, logger,
  );
  _updateRoutes(libDir, featureFile, screenClass, screenFile, logger);
  if (hasDataLayer) {
    _updateFeatureProviders(
      libDir, featureFile, featureClass, screenClass, screenFile, methodName, logger,
    );
  }

  logger.success('\n✅ $screenClass screen added to $featureClass!');
  if (hasDataLayer) {
    logger.info('\n📦 Next steps:');
    logger.info('1. Replace Future<dynamic> with your actual response type in the datasource/repository/usecase');
    logger.info('2. Implement the API call in ${featureClass}RemoteDatasourceImpl.$methodName()');
    logger.info(
      '3. Run `dart run build_runner build --delete-conflicting-outputs` '
      'to generate the new providers',
    );
  } else {
    logger.info(
      '\n📦 Run `dart run build_runner build --delete-conflicting-outputs` '
      'to generate the new provider.',
    );
  }
}

// ---------------------------------------------------------------------------
// Screen state + controller
// ---------------------------------------------------------------------------
void _createProviderFiles(
  String featureFile,
  String screenClass,
  String screenFile,
  Directory screenBaseDir,
  String featureBarrelPrefix,
  String corePrefix,
  bool hasDataLayer,
  String methodName,
  String stateManagement,
  Logger logger,
) {
  final dir = '${screenBaseDir.path}/providers';
  final usecaseProvider = '${methodName}UsecaseProvider';

  if (stateManagement == 'form') {
    // ── State ─────────────────────────────────────────────────────────────
    File('$dir/${screenFile}_state.dart')
      ..createSync(recursive: true)
      ..writeAsStringSync('''import 'package:equatable/equatable.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The current submission attempt (if any). Riverpod's `AsyncValue` already
/// models loading/data/error, so there's no separate `ApiStatus` enum here.
class ${screenClass}ScreenState extends Equatable {
  final AsyncValue<dynamic>? submission;

  const ${screenClass}ScreenState({this.submission});

  ${screenClass}ScreenState copyWith({AsyncValue<dynamic>? submission}) {
    return ${screenClass}ScreenState(submission: submission ?? this.submission);
  }

  @override
  List<Object?> get props => [submission];
}
''');
    logger.success('🧱 Created: ${_relPath(featureFile, screenFile, 'providers', '${screenFile}_state.dart')}');

    // ── Controller ────────────────────────────────────────────────────────
    final controllerBody = hasDataLayer
        ? '''  Future<void> submit() async {
    state = state.copyWith(submission: const AsyncValue.loading());
    final usecase = ref.read($usecaseProvider);
    state = state.copyWith(
      submission: await executeUsecase(() => usecase(NoParams())),
    );
  }'''
        : '''  // TODO: Inject required usecases and implement submit()
  Future<void> submit() async {
    // state = state.copyWith(submission: const AsyncValue.loading());
    // final usecase = ref.read(someUsecaseProvider);
    // state = state.copyWith(
    //   submission: await executeUsecase(() => usecase(NoParams())),
    // );
  }''';

    File('$dir/${screenFile}_provider.dart')
      ..createSync(recursive: true)
      ..writeAsStringSync('''import 'package:riverpod_annotation/riverpod_annotation.dart';
import '${corePrefix}core/shared/shared_exports.dart';
import '$featureBarrelPrefix${featureFile}_exports.dart';
import '${screenFile}_state.dart';

part '${screenFile}_provider.g.dart';

@riverpod
class ${screenClass}Controller extends _\$${screenClass}Controller {
  @override
  ${screenClass}ScreenState build() => const ${screenClass}ScreenState();

$controllerBody
}
''');
    logger.success('🧱 Created: ${_relPath(featureFile, screenFile, 'providers', '${screenFile}_provider.dart')}');
  } else {
    // 'async' shape — the whole state IS the async value, no wrapper class.
    final buildBody = hasDataLayer
        ? '''  @override
  Future<dynamic> build() async {
    final usecase = ref.read($usecaseProvider);
    final result = await usecase(NoParams());
    return result.fold((failure) => throw failure, (data) => data);
  }'''
        : '''  // TODO: Inject required usecases here
  @override
  Future<dynamic> build() async {
    // TODO: Fetch your data here
    throw UnimplementedError();
  }''';

    File('$dir/${screenFile}_provider.dart')
      ..createSync(recursive: true)
      ..writeAsStringSync('''import 'package:riverpod_annotation/riverpod_annotation.dart';
import '${corePrefix}core/shared/shared_exports.dart';
import '$featureBarrelPrefix${featureFile}_exports.dart';

part '${screenFile}_provider.g.dart';

@riverpod
class ${screenClass}Controller extends _\$${screenClass}Controller {
$buildBody
}
''');
    logger.success('🧱 Created: ${_relPath(featureFile, screenFile, 'providers', '${screenFile}_provider.dart')}');
  }
}

// ---------------------------------------------------------------------------
// View file
// ---------------------------------------------------------------------------
void _createViewFile(
  String featureFile,
  String screenClass,
  String screenFile,
  Directory screenBaseDir,
  String featureBarrelPrefix,
  String corePrefix,
  String stateManagement,
  Logger logger,
) {
  final viewPath = '${screenBaseDir.path}/views/${screenFile}_view.dart';
  final controllerProvider = '${_lowerFirst(screenClass)}ControllerProvider';

  if (stateManagement == 'form') {
    File(viewPath)
      ..createSync(recursive: true)
      ..writeAsStringSync('''import 'package:flutter/material.dart';
import '${corePrefix}core/shared/shared_exports.dart';
import '${corePrefix}core/widgets/widgets_exports.dart';
import '${corePrefix}core/utils/utils_exports.dart';
import '$featureBarrelPrefix${featureFile}_exports.dart';

class ${screenClass}View extends ConsumerWidget {
  const ${screenClass}View({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen<${screenClass}ScreenState>($controllerProvider, (previous, next) {
      final submission = next.submission;
      if (submission == null || submission == previous?.submission) return;

      submission.when(
        loading: () {},
        data: (_) => AppToastsUtils.showSuccessTop(context, 'Success!'),
        error: (error, stackTrace) {
          if (error is! Failure) return;
          AppToastsUtils.showErrorTop(context, AppFailureMapper.map(error).message);
        },
      );
    });

    final isLoading = ref.watch(
      $controllerProvider.select((s) => s.submission?.isLoading ?? false),
    );

    return UnfocusWrapper(
      child: Scaffold(
        appBar: CustomAppBar(title: '$screenClass'),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: ListView(
              shrinkWrap: true,
              children: [
                // TODO: Add your UI widgets here
                const Text('$screenClass View'),
                heightBox(context.screenHeight * 0.05),
                CustomButton(
                  isLoading: isLoading,
                  label: 'Submit',
                  onPressed: () => ref.read($controllerProvider.notifier).submit(),
                  radius: 10,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
''');
  } else {
    File(viewPath)
      ..createSync(recursive: true)
      ..writeAsStringSync('''import 'package:flutter/material.dart';
import '${corePrefix}core/shared/shared_exports.dart';
import '${corePrefix}core/widgets/widgets_exports.dart';
import '$featureBarrelPrefix${featureFile}_exports.dart';

class ${screenClass}View extends ConsumerWidget {
  const ${screenClass}View({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch($controllerProvider);

    return Scaffold(
      appBar: CustomAppBar(title: '$screenClass'),
      body: AsyncValueWidget<dynamic>(
        value: state,
        onRetry: () => ref.invalidate($controllerProvider),
        builder: (context, data) {
          // TODO: Build your UI from `data` here
          return const Center(child: Text('$screenClass View'));
        },
      ),
    );
  }
}
''');
  }

  logger.success('🧱 Created: ${_relPath(featureFile, screenFile, 'views', '${screenFile}_view.dart')}');
}

// ---------------------------------------------------------------------------
// Add method to existing datasource  (existing feature only)
// ---------------------------------------------------------------------------
void _addDatasourceMethod(
  Directory featureDir,
  String featureFile,
  String featureClass,
  String screenFile,
  String screenClass,
  String methodName,
  Logger logger,
) {
  final dsPath =
      '${featureDir.path}/data/datasources/${featureFile}_remote_datasource/${featureFile}_remote_datasource.dart';
  final dsFile = File(dsPath);
  if (!dsFile.existsSync()) {
    logger.warn('⚠️  Datasource not found at $dsPath. Add $methodName() manually.');
    return;
  }

  String content = dsFile.readAsStringSync();
  if (content.contains('$methodName()')) {
    logger.warn('⚠️  $methodName() already in datasource.');
    return;
  }

  // Insert abstract method into the interface (before impl class declaration)
  final implMarker = 'class ${featureClass}RemoteDatasourceImpl';
  final implIdx = content.indexOf(implMarker);
  if (implIdx != -1) {
    final interfaceClose = content.lastIndexOf('}', implIdx);
    content =
        '${content.substring(0, interfaceClose)}'
        '  Future<dynamic> $methodName();\n'
        '${content.substring(interfaceClose)}';
  }

  // Re-find impl class position after modification, then insert override before last }
  final updatedImplIdx = content.indexOf(implMarker);
  if (updatedImplIdx != -1) {
    final lastBrace = content.lastIndexOf('}');
    content =
        '${content.substring(0, lastBrace)}'
        '\n  @override\n'
        '  Future<dynamic> $methodName() async {\n'
        '    // TODO: implement $methodName API call\n'
        '    throw UnimplementedError(\'$methodName not implemented\');\n'
        '  }\n'
        '${content.substring(lastBrace)}';
  }

  dsFile.writeAsStringSync(content);
  logger.success('🔌 Added $methodName() to I${featureClass}RemoteDatasource');
}

// ---------------------------------------------------------------------------
// Add method to existing repository interface + impl  (existing feature only)
// ---------------------------------------------------------------------------
void _addRepositoryMethod(
  Directory featureDir,
  String featureFile,
  String featureClass,
  String screenFile,
  String screenClass,
  String methodName,
  Logger logger,
) {
  // ── Repository interface ──────────────────────────────────────────────────
  final repoInterfaceFile = File(
    '${featureDir.path}/domain/repositories/${featureFile}_repository.dart',
  );
  if (repoInterfaceFile.existsSync()) {
    String content = repoInterfaceFile.readAsStringSync();
    if (!content.contains('$methodName()')) {
      // Add entity import if missing
      final entityImport = "import '../entities/${screenFile}_entity.dart';";
      if (!content.contains(entityImport)) {
        final lastImport = RegExp(r"import '[^']+';").allMatches(content);
        if (lastImport.isNotEmpty) {
          final insertAt = lastImport.last.end;
          content = '${content.substring(0, insertAt)}\n$entityImport${content.substring(insertAt)}';
        }
      }
      final lastBrace = content.lastIndexOf('}');
      content =
          '${content.substring(0, lastBrace)}'
          '  Future<Either<Failure, ${screenClass}Entity>> $methodName();\n'
          '${content.substring(lastBrace)}';
      repoInterfaceFile.writeAsStringSync(content);
      logger.success('🗂  Added $methodName() to I${featureClass}Repository interface');
    } else {
      logger.warn('⚠️  $methodName() already in repository interface.');
    }
  } else {
    logger.warn('⚠️  Repository interface not found. Add $methodName() manually.');
  }

  // ── Repository impl ───────────────────────────────────────────────────────
  final repoImplFile = File(
    '${featureDir.path}/data/repositories_impl/${featureFile}_repository_impl.dart',
  );
  if (repoImplFile.existsSync()) {
    String content = repoImplFile.readAsStringSync();
    if (!content.contains('$methodName()')) {
      // Add entity import if missing
      final entityImport = "import '../../domain/entities/${screenFile}_entity.dart';";
      if (!content.contains(entityImport)) {
        final lastImport = RegExp(r"import '[^']+';").allMatches(content);
        if (lastImport.isNotEmpty) {
          final insertAt = lastImport.last.end;
          content = '${content.substring(0, insertAt)}\n$entityImport${content.substring(insertAt)}';
        }
      }
      final lastBrace = content.lastIndexOf('}');
      content =
          '${content.substring(0, lastBrace)}'
          '\n  @override\n'
          '  Future<Either<Failure, ${screenClass}Entity>> $methodName() {\n'
          '    return execute(\n'
          '      call: () async {\n'
          '        final result = await _dataSource.$methodName();\n'
          '        // TODO: map result to ${screenClass}Entity\n'
          '        return ${screenClass}Entity();\n'
          '      },\n'
          '    );\n'
          '  }\n'
          '${content.substring(lastBrace)}';
      repoImplFile.writeAsStringSync(content);
      logger.success('🗂  Added $methodName() to ${featureClass}RepositoryImpl');
    } else {
      logger.warn('⚠️  $methodName() already in repository impl.');
    }
  } else {
    logger.warn('⚠️  Repository impl not found. Add $methodName() manually.');
  }
}

// ---------------------------------------------------------------------------
// Create usecase  (existing feature only)
// ---------------------------------------------------------------------------
void _createUsecase(
  Directory featureDir,
  String featureFile,
  String featureClass,
  String screenFile,
  String screenClass,
  String methodName,
  Logger logger,
) {
  final usecaseDir = Directory('${featureDir.path}/domain/usecases');
  usecaseDir.createSync(recursive: true);

  final usecaseFile = File('${usecaseDir.path}/${screenFile}_usecase.dart');
  if (usecaseFile.existsSync()) {
    logger.warn('⚠️  ${screenFile}_usecase.dart already exists.');
    return;
  }

  // Repository interface class name — read from file to get exact name (handles typo variants)
  String repoInterfaceName = 'I${featureClass}Repository';
  final repoFile = File(
    '${featureDir.path}/domain/repositories/${featureFile}_repository.dart',
  );
  if (repoFile.existsSync()) {
    final repoContent = repoFile.readAsStringSync();
    final match = RegExp(r'abstract\s+interface\s+class\s+(\w+)').firstMatch(repoContent);
    if (match != null) repoInterfaceName = match.group(1)!;
  }

  usecaseFile
    ..createSync(recursive: true)
    ..writeAsStringSync(
      "import '../../../../core/shared/shared_exports.dart';\n"
      "import '../../${featureFile}_exports.dart';\n"
      "\n"
      "class ${screenClass}Usecase implements Usecase<${screenClass}Entity, NoParams> {\n"
      "  final $repoInterfaceName repository;\n"
      "\n"
      "  ${screenClass}Usecase({required this.repository});\n"
      "\n"
      "  @override\n"
      "  Future<Either<Failure, ${screenClass}Entity>> call(NoParams params) {\n"
      "    return repository.$methodName();\n"
      "  }\n"
      "}\n",
    );

  logger.success(
    '🧩 Created: lib/features/$featureFile/domain/usecases/${screenFile}_usecase.dart',
  );
}

// ---------------------------------------------------------------------------
// Update feature barrel
// ---------------------------------------------------------------------------
void _updateFeatureBarrel(
  Directory featureDir,
  String featureFile,
  String screenFile,
  String stateManagement,
  bool useScreenFolder,
  bool hasDataLayer,
  Logger logger,
) {
  final barrelFile = File('${featureDir.path}/${featureFile}_exports.dart');

  if (!barrelFile.existsSync()) {
    logger.warn('⚠️  ${featureFile}_exports.dart not found. Add exports manually.');
    return;
  }

  String content = barrelFile.readAsStringSync();

  final prefix = useScreenFolder ? './presentation/$screenFile' : './presentation';

  final presentationExports = stateManagement == 'form'
      ? '\n// Presentation — $screenFile screen\n'
        "export '$prefix/providers/${screenFile}_provider.dart';\n"
        "export '$prefix/providers/${screenFile}_state.dart';\n"
        "export '$prefix/views/${screenFile}_view.dart';"
      : '\n// Presentation — $screenFile screen\n'
        "export '$prefix/providers/${screenFile}_provider.dart';\n"
        "export '$prefix/views/${screenFile}_view.dart';";

  final usecaseExport = hasDataLayer
      ? "\nexport './domain/entities/${screenFile}_entity.dart';"
        "\nexport './domain/usecases/${screenFile}_usecase.dart';"
      : '';

  // Guard: already exported?
  if (content.contains('${screenFile}_view.dart') ||
      content.contains('${screenFile}_provider.dart')) {
    logger.warn('⚠️  Exports for $screenFile already present in ${featureFile}_exports.dart');
    return;
  }

  final lastExport = RegExp(r"export '[^']+';").allMatches(content);
  final insertion = '$presentationExports$usecaseExport\n';
  if (lastExport.isNotEmpty) {
    final insertAt = lastExport.last.end;
    content = '${content.substring(0, insertAt)}\n$insertion${content.substring(insertAt)}';
  } else {
    content = '${content.trimRight()}\n$insertion';
  }

  barrelFile.writeAsStringSync(content);
  logger.success(
    '📦 Appended $screenFile exports to lib/features/$featureFile/${featureFile}_exports.dart',
  );
}

// ---------------------------------------------------------------------------
// Update routes
// ---------------------------------------------------------------------------
void _updateRoutes(
  Directory libDir,
  String featureFile,
  String screenClass,
  String screenFile,
  Logger logger,
) {
  _updateRoutePaths(File('${libDir.path}/routes/route_paths.dart'), screenFile, logger);
  _updateRouteNames(File('${libDir.path}/routes/route_names.dart'), screenFile, logger);
  _updateRoutesFile(
    File('${libDir.path}/routes/routes.dart'), featureFile, screenClass, screenFile, logger,
  );
}

void _updateRoutePaths(File file, String screenFile, Logger logger) {
  if (!file.existsSync()) { logger.warn('⚠️  route_paths.dart not found.'); return; }
  String content = file.readAsStringSync();
  if (content.contains("static const String $screenFile")) {
    logger.warn('⚠️  Path for $screenFile already in route_paths.dart'); return;
  }
  final brace = content.lastIndexOf('}');
  content = '${content.substring(0, brace)}'
      "  static const String $screenFile = '/$screenFile';\n"
      '${content.substring(brace)}';
  file.writeAsStringSync(content);
  logger.success('🧭 Added $screenFile to route_paths.dart');
}

void _updateRouteNames(File file, String screenFile, Logger logger) {
  if (!file.existsSync()) { logger.warn('⚠️  route_names.dart not found.'); return; }
  String content = file.readAsStringSync();
  if (content.contains("static const String $screenFile")) {
    logger.warn('⚠️  Name for $screenFile already in route_names.dart'); return;
  }
  final brace = content.lastIndexOf('}');
  content = '${content.substring(0, brace)}'
      "  static const String $screenFile = '$screenFile';\n"
      '${content.substring(brace)}';
  file.writeAsStringSync(content);
  logger.success('🧭 Added $screenFile to route_names.dart');
}

void _updateRoutesFile(
  File file, String featureFile, String screenClass, String screenFile, Logger logger,
) {
  if (!file.existsSync()) { logger.warn('⚠️  routes.dart not found.'); return; }
  String content = file.readAsStringSync();
  if (content.contains('RoutePaths.$screenFile') || content.contains('${screenClass}View()')) {
    logger.warn('⚠️  Route for $screenFile already in routes.dart'); return;
  }

  final barrelImport = "import '../features/$featureFile/${featureFile}_exports.dart';";
  if (!content.contains("features/$featureFile/")) {
    final lastImport = RegExp(r"import '[^']+';").allMatches(content);
    if (lastImport.isNotEmpty) {
      final insertAt = lastImport.last.end;
      content = '${content.substring(0, insertAt)}\n$barrelImport${content.substring(insertAt)}';
    }
  }

  final newRoute = '''      GoRoute(
        path: RoutePaths.$screenFile,
        name: RouteNames.$screenFile,
        builder: (context, state) => const ${screenClass}View(),
      ),''';

  final routesMatch = RegExp(r'routes:\s*\[').firstMatch(content);
  if (routesMatch != null) {
    final routesEnd = content.indexOf(']', routesMatch.end);
    final beforeClosing = content.lastIndexOf(')', routesEnd);
    if (beforeClosing != -1) {
      final insertAt = content.indexOf(',', beforeClosing) + 1;
      content = '${content.substring(0, insertAt)}\n$newRoute${content.substring(insertAt)}';
    }
  }

  file.writeAsStringSync(content);
  logger.success('🧭 Added $screenClass route to routes.dart');
}

// ---------------------------------------------------------------------------
// Update `<feature>_providers.dart`  (existing feature only — datasource,
// repository, usecase. The screen controller itself needs no registration:
// `@riverpod` codegen creates its provider automatically.)
// ---------------------------------------------------------------------------
void _updateFeatureProviders(
  Directory libDir,
  String featureFile,
  String featureClass,
  String screenClass,
  String screenFile,
  String methodName,
  Logger logger,
) {
  final usecaseType = '${screenClass}Usecase';
  final lcFeature = _lowerFirst(featureClass);
  final providersFile = File('${libDir.path}/features/$featureFile/${featureFile}_providers.dart');

  if (!providersFile.existsSync()) {
    providersFile
      ..createSync(recursive: true)
      ..writeAsStringSync(
        '''import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../core/providers/network_providers.dart';
import 'data/datasources/${featureFile}_remote_datasource/${featureFile}_remote_datasource.dart';
import 'data/repositories_impl/${featureFile}_repository_impl.dart';
import 'domain/repositories/${featureFile}_repository.dart';
import 'domain/usecases/${screenFile}_usecase.dart';

part '${featureFile}_providers.g.dart';

@Riverpod(keepAlive: true)
I${featureClass}RemoteDatasource ${lcFeature}RemoteDatasource(Ref ref) =>
    ${featureClass}RemoteDatasourceImpl(dioHelper: ref.watch(dioHelperProvider));

@Riverpod(keepAlive: true)
I${featureClass}Repository ${lcFeature}Repository(Ref ref) =>
    ${featureClass}RepositoryImpl(dataSource: ref.watch(${lcFeature}RemoteDatasourceProvider));

@Riverpod(keepAlive: true)
$usecaseType ${methodName}Usecase(Ref ref) =>
    $usecaseType(repository: ref.watch(${lcFeature}RepositoryProvider));
''',
      );
    logger.success('🔧 Created: lib/features/$featureFile/${featureFile}_providers.dart');
    return;
  }

  String content = providersFile.readAsStringSync();

  // Datasource + repository providers: register once per feature.
  if (!content.contains('${lcFeature}RemoteDatasource(Ref ref)') &&
      !content.contains('${lcFeature}Repository(Ref ref)')) {
    final usecaseImport = "import 'domain/usecases/${screenFile}_usecase.dart';";
    if (!content.contains(usecaseImport)) {
      final lastImport = RegExp(r"import '[^']+';").allMatches(content);
      if (lastImport.isNotEmpty) {
        final insertAt = lastImport.last.end;
        content = '${content.substring(0, insertAt)}\n$usecaseImport${content.substring(insertAt)}';
      }
    }
    content += '''

@Riverpod(keepAlive: true)
I${featureClass}RemoteDatasource ${lcFeature}RemoteDatasource(Ref ref) =>
    ${featureClass}RemoteDatasourceImpl(dioHelper: ref.watch(dioHelperProvider));

@Riverpod(keepAlive: true)
I${featureClass}Repository ${lcFeature}Repository(Ref ref) =>
    ${featureClass}RepositoryImpl(dataSource: ref.watch(${lcFeature}RemoteDatasourceProvider));
''';
    providersFile.writeAsStringSync(content);
    logger.success('🔧 Registered datasource + repository in ${featureFile}_providers.dart');
    content = providersFile.readAsStringSync();
  }

  // Usecase provider for this screen.
  if (!content.contains('$usecaseType ${methodName}Usecase(Ref ref)')) {
    final usecaseImport = "import 'domain/usecases/${screenFile}_usecase.dart';";
    if (!content.contains(usecaseImport)) {
      final lastImport = RegExp(r"import '[^']+';").allMatches(content);
      if (lastImport.isNotEmpty) {
        final insertAt = lastImport.last.end;
        content = '${content.substring(0, insertAt)}\n$usecaseImport${content.substring(insertAt)}';
      }
    }
    content += '''

@Riverpod(keepAlive: true)
$usecaseType ${methodName}Usecase(Ref ref) =>
    $usecaseType(repository: ref.watch(${lcFeature}RepositoryProvider));
''';
    providersFile.writeAsStringSync(content);
    logger.success('🔧 Registered $usecaseType in ${featureFile}_providers.dart');
  } else {
    logger.warn('⚠️  $usecaseType already registered.');
  }
}

// ---------------------------------------------------------------------------
// Create entity  (existing feature only)
// ---------------------------------------------------------------------------
void _createEntity(
  Directory featureDir,
  String featureFile,
  String screenFile,
  String screenClass,
  Logger logger,
) {
  final entityDir = Directory('${featureDir.path}/domain/entities');
  entityDir.createSync(recursive: true);

  final entityFile = File('${entityDir.path}/${screenFile}_entity.dart');
  if (entityFile.existsSync()) {
    logger.warn('⚠️  ${screenFile}_entity.dart already exists.');
    return;
  }

  entityFile
    ..createSync(recursive: true)
    ..writeAsStringSync(
      'class ${screenClass}Entity {\n'
      '  // TODO: Add properties\n'
      '  const ${screenClass}Entity();\n'
      '}\n',
    );
  logger.success(
    '🏷  Created: lib/features/$featureFile/domain/entities/${screenFile}_entity.dart',
  );
}

// ---------------------------------------------------------------------------
// Add endpoint to ApiEndPoints  (existing feature only)
// ---------------------------------------------------------------------------
void _addApiEndpoint(
  Directory libDir,
  String featureFile,
  String screenFile,
  String methodName,
  Logger logger,
) {
  final endpointsFile = File('${libDir.path}/core/constants/api_endpoints.dart');
  if (!endpointsFile.existsSync()) {
    logger.warn('⚠️  api_endpoints.dart not found. Add $methodName endpoint manually.');
    return;
  }

  String content = endpointsFile.readAsStringSync();
  if (content.contains('static String get $methodName')) {
    logger.warn('⚠️  $methodName endpoint may already exist in api_endpoints.dart.');
    return;
  }

  final lastBrace = content.lastIndexOf('}');
  content =
      '${content.substring(0, lastBrace)}'
      "  static String get $methodName => '\${baseUrl}$featureFile/$screenFile';\n"
      '${content.substring(lastBrace)}';
  endpointsFile.writeAsStringSync(content);
  logger.success('🌐 Added $methodName endpoint to ApiEndPoints');
}

// ---------------------------------------------------------------------------
// Helpers
// ---------------------------------------------------------------------------
String _relPath(String featureFile, String screenFile, String subFolder, String fileName) {
  return featureFile != screenFile
      ? 'lib/features/$featureFile/presentation/$screenFile/$subFolder/$fileName'
      : 'lib/features/$featureFile/presentation/$subFolder/$fileName';
}

String _toPascalCase(String text) {
  return text.split('_').map((word) {
    if (word.isEmpty) return '';
    return word[0].toUpperCase() + word.substring(1).toLowerCase();
  }).join('');
}

String _toSnakeCase(String text) {
  return text
      .replaceAllMapped(RegExp(r'[A-Z]'), (match) => '_${match.group(0)}')
      .toLowerCase()
      .replaceAll(RegExp(r'^_'), '');
}

String _toCamelCase(String snake) {
  final parts = snake.split('_');
  if (parts.isEmpty) return snake;
  return parts[0] +
      parts.skip(1).map((w) => w.isEmpty ? '' : w[0].toUpperCase() + w.substring(1)).join('');
}

/// Lowercases just the first character of an already-PascalCase identifier
/// (e.g. `OrderDetail` -> `orderDetail`). `featureClass`/`screenClass` are
/// already PascalCase, so re-deriving PascalCase from them via
/// `_toPascalCase` (which assumes snake_case input) would mangle any
/// multi-word value that has no underscores.
String _lowerFirst(String text) =>
    text.isEmpty ? text : text[0].toLowerCase() + text.substring(1);
