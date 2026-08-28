import 'dart:io';
import 'package:mason/mason.dart';

Future<void> run(HookContext context) async {
  final logger = context.logger;

  // ── Vars ──────────────────────────────────────────────────────────────────
  final featureName = context.vars['feature_name'] as String;
  final rawScreenName = context.vars['initial_screen_name'] as String;
  // If the user left initial_screen_name blank, fall back to the feature name.
  final screenName =
      rawScreenName.trim().isEmpty ? featureName : rawScreenName.trim();

  final featureClass = _toPascalCase(featureName);
  final featureFile = _toSnakeCase(featureName);
  final screenClass = _toPascalCase(screenName);
  final screenFile = _toSnakeCase(screenName);

  logger.info('\n🚀 Creating feature: $featureName');
  logger.info('   Screen: $screenName');
  logger.info('   Feature class: $featureClass | Screen class: $screenClass\n');

  final libDir = Directory('lib');
  if (!libDir.existsSync()) {
    libDir.createSync(recursive: true);
  }

  _createCleanFeature(
      libDir, featureClass, featureFile, screenClass, screenFile, logger,);

  logger.success('\n✅ $featureClass feature created successfully!');
  logger.info('\n📦 Next steps:');
  logger.info('1. Update API endpoints in datasource');
  logger.info('2. Define your models in data/models/');
  logger.info('3. Implement business logic in usecases');
  logger.info('4. Design UI in presentation/$screenFile/views/');
  logger.info(
    '5. Run `dart run build_runner build --delete-conflicting-outputs` '
    'to generate the new providers',
  );
}

// ---------------------------------------------------------------------------
// 🧩 CREATE CLEAN FEATURE
// ---------------------------------------------------------------------------
void _createCleanFeature(
  Directory libDir,
  String featureClass,
  String featureFile,
  String screenClass,
  String screenFile,
  Logger logger,
) {
  final featureDir = Directory('${libDir.path}/features/$featureFile');

  // ── Directory tree ────────────────────────────────────────────────────────
  final dirs = [
    'features',
    'features/$featureFile',
    // Data layer
    'features/$featureFile/data',
    'features/$featureFile/data/datasources',
    'features/$featureFile/data/datasources/${featureFile}_remote_datasource',
    'features/$featureFile/data/models',
    'features/$featureFile/data/models/request_models',
    'features/$featureFile/data/models/response_models',
    'features/$featureFile/data/repositories_impl',
    // Domain layer
    'features/$featureFile/domain',
    'features/$featureFile/domain/entities',
    'features/$featureFile/domain/repositories',
    'features/$featureFile/domain/usecases',
    // Presentation layer — nested under screen name
    'features/$featureFile/presentation',
    'features/$featureFile/presentation/$screenFile',
    'features/$featureFile/presentation/$screenFile/providers',
    'features/$featureFile/presentation/$screenFile/views',
  ];

  for (final folder in dirs) {
    Directory('${libDir.path}/$folder').createSync(recursive: true);
    logger.success('📁 Created: lib/$folder');
  }

  // ── Files ─────────────────────────────────────────────────────────────────
  _createProviderFiles(
      featureDir, featureClass, featureFile, screenClass, screenFile, logger,);
  _createDataSourceFiles(featureDir, featureClass, featureFile, logger);
  _createRepositoryFiles(featureDir, featureClass, featureFile, logger);
  _createUseCaseFiles(
      featureDir, featureClass, featureFile, screenClass, screenFile, logger,);
  _createEntityFiles(featureDir, featureClass, featureFile, logger);

  _updateRoutes(libDir, featureFile, screenClass, screenFile, logger);
  _createFeatureProviders(
      libDir, featureClass, featureFile, screenClass, screenFile, logger,);
  _updateApiEndpoints(libDir, featureFile, logger);
  _createFeatureBarrel(
      libDir, featureDir, featureClass, featureFile, screenFile, logger,);
}

// ---------------------------------------------------------------------------
// 🧩 Screen state + controller (nested at presentation/{screenFile}/providers/)
// ---------------------------------------------------------------------------
void _createProviderFiles(
  Directory featureDir,
  String featureClass,
  String featureFile,
  String screenClass,
  String screenFile,
  Logger logger,
) {
  final providersDir = '${featureDir.path}/presentation/$screenFile/providers';
  final viewDir = '${featureDir.path}/presentation/$screenFile/views';
  final lcScreen = _lowerFirst(screenClass);

  // ── View ─────────────────────────────────────────────────────────────────
  File('$viewDir/${screenFile}_view.dart')
    ..createSync(recursive: true)
    ..writeAsStringSync('''import 'package:flutter/material.dart';
import '../../../../../core/shared/shared_exports.dart';
import '../../../../../core/widgets/widgets_exports.dart';
import '../../../../../core/utils/utils_exports.dart';
import '../providers/${screenFile}_provider.dart';
import '../providers/${screenFile}_state.dart';

class ${screenClass}View extends ConsumerWidget {
  const ${screenClass}View({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen<${screenClass}ScreenState>(${lcScreen}ControllerProvider, (previous, next) {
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
      ${lcScreen}ControllerProvider.select((s) => s.submission?.isLoading ?? false),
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
                  onPressed: () => ref.read(${lcScreen}ControllerProvider.notifier).submit(),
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
  logger.success(
    '🧱 Created: lib/features/$featureFile/presentation/$screenFile/views/${screenFile}_view.dart',
  );

  // ── State ─────────────────────────────────────────────────────────────────
  File('$providersDir/${screenFile}_state.dart')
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
  logger.success(
    '🧱 Created: lib/features/$featureFile/presentation/$screenFile/providers/${screenFile}_state.dart',
  );

  // ── Controller ───────────────────────────────────────────────────────────
  File('$providersDir/${screenFile}_provider.dart')
    ..createSync(recursive: true)
    ..writeAsStringSync('''import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../../../core/shared/shared_exports.dart';
import '../../../${featureFile}_providers.dart';
import '${screenFile}_state.dart';

part '${screenFile}_provider.g.dart';

@riverpod
class ${screenClass}Controller extends _\$${screenClass}Controller {
  @override
  ${screenClass}ScreenState build() => const ${screenClass}ScreenState();

  Future<void> submit() async {
    state = state.copyWith(submission: const AsyncValue.loading());
    final usecase = ref.read(${lcScreen}UsecaseProvider);
    state = state.copyWith(
      submission: await executeUsecase(() => usecase(NoParams())),
    );
  }
}
''');
  logger.success(
    '🧱 Created: lib/features/$featureFile/presentation/$screenFile/providers/${screenFile}_provider.dart',
  );
}

// ---------------------------------------------------------------------------
// 🧩 DataSource Files
// ---------------------------------------------------------------------------
void _createDataSourceFiles(
  Directory featureDir,
  String featureClass,
  String featureFile,
  Logger logger,
) {
  final dsDir = '${featureDir.path}/data/datasources/${featureFile}_remote_datasource';
  File('$dsDir/${featureFile}_remote_datasource.dart')
    ..createSync(recursive: true)
    ..writeAsStringSync('''import '../../../../../core/constants/const_exports.dart';
import '../../../../../core/shared/shared_exports.dart';

abstract interface class I${featureClass}RemoteDatasource {
  // TODO: Define your datasource methods here
  Future<dynamic> performAction();
}

class ${featureClass}RemoteDatasourceImpl extends BaseRemoteDatasource
    implements I${featureClass}RemoteDatasource {
  ${featureClass}RemoteDatasourceImpl({required super.dioHelper});

  @override
  Future<dynamic> performAction() async {
    return post(
      url: ApiEndPoints.${_toLowerCamelCase(featureFile)},
      parser: (json) => json, // TODO: Replace with your model parser
      body: {}, // TODO: Add your request body
    );
  }
}
''');
  logger.success(
    '🧱 Created: lib/features/$featureFile/data/datasources/${featureFile}_remote_datasource/${featureFile}_remote_datasource.dart',
  );
}

// ---------------------------------------------------------------------------
// 🧩 Repository Files
// ---------------------------------------------------------------------------
void _createRepositoryFiles(
  Directory featureDir,
  String featureClass,
  String featureFile,
  Logger logger,
) {
  // Abstract interface — I-prefixed, matching this template's own features/.
  File('${featureDir.path}/domain/repositories/${featureFile}_repository.dart')
    ..createSync(recursive: true)
    ..writeAsStringSync('''import '../../../../core/shared/shared_exports.dart';

abstract interface class I${featureClass}Repository {
  // TODO: Define your repository methods here
  Future<Either<Failure, dynamic>> performAction();
}
''');
  logger.success(
    '🧱 Created: lib/features/$featureFile/domain/repositories/${featureFile}_repository.dart',
  );

  // Implementation
  File(
      '${featureDir.path}/data/repositories_impl/${featureFile}_repository_impl.dart',)
    ..createSync(recursive: true)
    ..writeAsStringSync('''import '../../../../core/shared/shared_exports.dart';
import '../../domain/repositories/${featureFile}_repository.dart';
import '../datasources/${featureFile}_remote_datasource/${featureFile}_remote_datasource.dart';

class ${featureClass}RepositoryImpl extends BaseRepository
    implements I${featureClass}Repository {
  final I${featureClass}RemoteDatasource _dataSource;

  ${featureClass}RepositoryImpl({required I${featureClass}RemoteDatasource dataSource})
      : _dataSource = dataSource;

  @override
  Future<Either<Failure, dynamic>> performAction() {
    return execute(
      call: () => _dataSource.performAction(),
    );
  }
}
''');
  logger.success(
    '🧱 Created: lib/features/$featureFile/data/repositories_impl/${featureFile}_repository_impl.dart',
  );
}

// ---------------------------------------------------------------------------
// 🧩 UseCase Files — named after the first screen action
// ---------------------------------------------------------------------------
void _createUseCaseFiles(
  Directory featureDir,
  String featureClass,
  String featureFile,
  String screenClass,
  String screenFile,
  Logger logger,
) {
  File('${featureDir.path}/domain/usecases/${screenFile}_usecase.dart')
    ..createSync(recursive: true)
    ..writeAsStringSync('''import '../../../../core/shared/shared_exports.dart';
import '../repositories/${featureFile}_repository.dart';

class ${screenClass}Usecase implements Usecase<dynamic, NoParams> {
  final I${featureClass}Repository repository;

  ${screenClass}Usecase({required this.repository});

  @override
  Future<Either<Failure, dynamic>> call(NoParams params) {
    return repository.performAction();
  }
}
''');
  logger.success(
    '🧱 Created: lib/features/$featureFile/domain/usecases/${screenFile}_usecase.dart',
  );
}

// ---------------------------------------------------------------------------
// 🧩 Entity Files
// ---------------------------------------------------------------------------
void _createEntityFiles(
  Directory featureDir,
  String featureClass,
  String featureFile,
  Logger logger,
) {
  File('${featureDir.path}/domain/entities/${featureFile}_entity.dart')
    ..createSync(recursive: true)
    ..writeAsStringSync('''import 'package:equatable/equatable.dart';

class ${featureClass}Entity extends Equatable {
  final String id;
  // TODO: Add your entity properties here

  const ${featureClass}Entity({required this.id});

  @override
  List<Object> get props => [id];
}
''');
  logger.success(
    '🧱 Created: lib/features/$featureFile/domain/entities/${featureFile}_entity.dart',
  );
}

// ---------------------------------------------------------------------------
// 🧩 Routes
// ---------------------------------------------------------------------------
void _updateRoutes(
  Directory libDir,
  String featureFile,
  String screenClass,
  String screenFile,
  Logger logger,
) {
  final routesDir = Directory('${libDir.path}/routes');
  if (!routesDir.existsSync()) routesDir.createSync(recursive: true);

  _updateRoutePaths(
      File('${routesDir.path}/route_paths.dart'), screenFile, logger,);
  _updateRouteNames(
      File('${routesDir.path}/route_names.dart'), screenFile, logger,);
  _updateRoutesFile(
      File('${routesDir.path}/routes.dart'), featureFile, screenClass, screenFile, logger,);
}

void _updateRoutePaths(File pathsFile, String screenFile, Logger logger) {
  if (!pathsFile.existsSync()) {
    pathsFile
      ..createSync(recursive: true)
      ..writeAsStringSync('''class RoutePaths {
  static const String $screenFile = '/$screenFile';
}
''');
    logger.success('🧭 Created: lib/routes/route_paths.dart');
    return;
  }

  String content = pathsFile.readAsStringSync();
  if (content.contains("static const String $screenFile")) {
    logger.warn('⚠️  Path for $screenFile already exists in route_paths.dart');
    return;
  }

  final closingBrace = content.lastIndexOf('}');
  content = '${content.substring(0, closingBrace)}'
      "  static const String $screenFile = '/$screenFile';\n"
      '${content.substring(closingBrace)}';
  pathsFile.writeAsStringSync(content);
  logger.success('🧭 Added $screenFile path to route_paths.dart');
}

void _updateRouteNames(File namesFile, String screenFile, Logger logger) {
  if (!namesFile.existsSync()) {
    namesFile
      ..createSync(recursive: true)
      ..writeAsStringSync('''class RouteNames {
  static const String $screenFile = '$screenFile';
}
''');
    logger.success('🧭 Created: lib/routes/route_names.dart');
    return;
  }

  String content = namesFile.readAsStringSync();
  if (content.contains("static const String $screenFile")) {
    logger.warn('⚠️  Name for $screenFile already exists in route_names.dart');
    return;
  }

  final closingBrace = content.lastIndexOf('}');
  content = '${content.substring(0, closingBrace)}'
      "  static const String $screenFile = '$screenFile';\n"
      '${content.substring(closingBrace)}';
  namesFile.writeAsStringSync(content);
  logger.success('🧭 Added $screenFile name to route_names.dart');
}

void _updateRoutesFile(
  File routesFile,
  String featureFile,
  String screenClass,
  String screenFile,
  Logger logger,
) {
  if (!routesFile.existsSync()) {
    routesFile
      ..createSync(recursive: true)
      ..writeAsStringSync(
        "import 'package:go_router/go_router.dart';\n"
        "import 'package:riverpod_annotation/riverpod_annotation.dart';\n"
        "import '../features/$featureFile/${featureFile}_exports.dart';\n"
        "import 'route_names.dart';\n"
        "import 'route_paths.dart';\n"
        '\n'
        "part 'routes.g.dart';\n"
        '\n'
        '@Riverpod(keepAlive: true)\n'
        'GoRouter appRouter(Ref ref) {\n'
        '  return GoRouter(\n'
        '    initialLocation: RoutePaths.$screenFile,\n'
        '    routes: [\n'
        '      GoRoute(\n'
        '        path: RoutePaths.$screenFile,\n'
        '        name: RouteNames.$screenFile,\n'
        '        builder: (context, state) => const ${screenClass}View(),\n'
        '      ),\n'
        '    ],\n'
        '  );\n'
        '}\n',
      );
    logger.success('🧭 Created: lib/routes/routes.dart');
    return;
  }

  String content = routesFile.readAsStringSync();
  if (content.contains('RoutePaths.$screenFile') ||
      content.contains('${screenClass}View()')) {
    logger.warn('⚠️  Route for $screenFile already exists in routes.dart');
    return;
  }

  // Add feature import if not already present
  final featureImport =
      "import '../features/$featureFile/${featureFile}_exports.dart';";
  if (!content.contains(featureImport)) {
    final lastImport = content.lastIndexOf("import '");
    if (lastImport != -1) {
      final endOfImport = content.indexOf(';', lastImport) + 1;
      content =
          '${content.substring(0, endOfImport)}\n$featureImport${content.substring(endOfImport)}';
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
      content =
          '${content.substring(0, insertAt)}\n$newRoute${content.substring(insertAt)}';
    }
  }

  routesFile.writeAsStringSync(content);
  logger.success('🧭 Added $screenClass route to routes.dart');
}

// ---------------------------------------------------------------------------
// 🧩 Feature Providers  (DataSource → Repository → Usecase, keepAlive: true)
// ---------------------------------------------------------------------------
void _createFeatureProviders(
  Directory libDir,
  String featureClass,
  String featureFile,
  String screenClass,
  String screenFile,
  Logger logger,
) {
  final providersFile = File('${libDir.path}/features/$featureFile/${featureFile}_providers.dart');
  if (providersFile.existsSync()) {
    logger.warn(
      '⚠️  features/$featureFile/${featureFile}_providers.dart already exists. Skipping.',
    );
    return;
  }

  final lcFeature = _lowerFirst(featureClass);
  final lcScreen = _lowerFirst(screenClass);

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

/// DataSource → Repository → Usecase, all `keepAlive: true` — built once,
/// reused for the app's lifetime (Riverpod's DI equivalent of the old
/// `sl.registerLazySingleton`).
@Riverpod(keepAlive: true)
I${featureClass}RemoteDatasource ${lcFeature}RemoteDatasource(Ref ref) =>
    ${featureClass}RemoteDatasourceImpl(dioHelper: ref.watch(dioHelperProvider));

@Riverpod(keepAlive: true)
I${featureClass}Repository ${lcFeature}Repository(Ref ref) =>
    ${featureClass}RepositoryImpl(dataSource: ref.watch(${lcFeature}RemoteDatasourceProvider));

@Riverpod(keepAlive: true)
${screenClass}Usecase ${lcScreen}Usecase(Ref ref) =>
    ${screenClass}Usecase(repository: ref.watch(${lcFeature}RepositoryProvider));
''',
    );
  logger.success('🔧 Created: lib/features/$featureFile/${featureFile}_providers.dart');
}

// ---------------------------------------------------------------------------
// 🧩 API Endpoints
// ---------------------------------------------------------------------------
void _updateApiEndpoints(Directory libDir, String featureFile, Logger logger) {
  final endpointsFile =
      File('${libDir.path}/core/constants/api_endpoints.dart');

  if (!endpointsFile.existsSync()) {
    logger.warn('⚠️  api_endpoints.dart not found. Skipping endpoint setup.');
    return;
  }

  // camelCase field name — must match the camelCase reference the generated
  // datasource uses (ApiEndPoints.${_toLowerCamelCase(featureFile)}).
  final fieldName = _toLowerCamelCase(featureFile);

  String content = endpointsFile.readAsStringSync();
  if (content.contains('static String get $fieldName')) {
    logger.warn(
      '⚠️  Endpoint for $featureFile already exists in api_endpoints.dart',
    );
    return;
  }

  final closingBrace = content.lastIndexOf('}');
  content = '${content.substring(0, closingBrace)}'
      "  static String get $fieldName => '\${baseUrl}$featureFile';\n"
      '${content.substring(closingBrace)}';
  endpointsFile.writeAsStringSync(content);
  logger.success('🔗 Added $fieldName endpoint to api_endpoints.dart');
}

// ---------------------------------------------------------------------------
// 🧩 Feature Barrel
// ---------------------------------------------------------------------------
void _createFeatureBarrel(
  Directory libDir,
  Directory featureDir,
  String featureClass,
  String featureFile,
  String screenFile,
  Logger logger,
) {
  final barrelFile = File('${featureDir.path}/${featureFile}_exports.dart');

  barrelFile
    ..createSync(recursive: true)
    ..writeAsStringSync(
        '''// $featureClass feature barrel — public API of this feature.
// Import this from outside the feature instead of individual file paths.

// Domain
export 'domain/entities/${featureFile}_entity.dart';
export 'domain/repositories/${featureFile}_repository.dart';

// Providers — DataSource/Repository/Usecase chain
export '${featureFile}_providers.dart';

// Presentation — $screenFile screen
export 'presentation/$screenFile/providers/${screenFile}_provider.dart';
export 'presentation/$screenFile/providers/${screenFile}_state.dart';
export 'presentation/$screenFile/views/${screenFile}_view.dart';
''');
  logger.success(
    '📦 Created: lib/features/$featureFile/${featureFile}_exports.dart',
  );
  logger.info(
    '   Import it where needed: '
    "import '../features/$featureFile/${featureFile}_exports.dart';",
  );
}

// ---------------------------------------------------------------------------
// Helpers
// ---------------------------------------------------------------------------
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

String _toLowerCamelCase(String text) {
  final pascal = _toPascalCase(text);
  return pascal[0].toLowerCase() + pascal.substring(1);
}

/// Lowercases just the first character of an already-PascalCase identifier
/// (e.g. `OrderDetail` -> `orderDetail`). Unlike [_toLowerCamelCase] — which
/// re-derives PascalCase from snake_case input and would mangle a multi-word
/// PascalCase string that has no underscores — this is safe to use on
/// `featureClass`/`screenClass` values, which are already PascalCase.
String _lowerFirst(String text) =>
    text.isEmpty ? text : text[0].toLowerCase() + text.substring(1);
