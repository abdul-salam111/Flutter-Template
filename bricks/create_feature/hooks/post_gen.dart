import 'dart:io';
import 'package:mason/mason.dart';

Future<void> run(HookContext context) async {
  final logger = context.logger;

  final pageName =
      context.vars['page_name'] ?? logger.prompt('Enter feature name:');
  final className = _toPascalCase(pageName);
  final fileName = _toSnakeCase(pageName);

  final libDir = Directory('${Directory.current.path}/lib');

  if (!_detectArchitecture(libDir)) {
    logger.err(
        '❌ Clean architecture not detected. Run setup_architecture first.');
    exit(1);
  }

  logger.info('\n🧠 Architecture: CleanMVVM + GetX');
  logger.info('Creating feature: $pageName\n');

  _createCleanFeature(libDir, className, fileName, logger);

  logger.success('\n✅ $className feature setup complete!');
}

// ---------------------------------------------------------------------------
// Architecture detection
// ---------------------------------------------------------------------------

bool _detectArchitecture(Directory libDir) {
  final featuresDir = Directory('${libDir.path}/features');
  if (!featuresDir.existsSync()) return false;
  final features = featuresDir.listSync().whereType<Directory>().toList();
  // Fresh project — no existing features yet, assume Clean Architecture
  if (features.isEmpty) return true;
  final first = features.first;
  return Directory('${first.path}/data').existsSync() &&
      Directory('${first.path}/domain').existsSync() &&
      Directory('${first.path}/presentation').existsSync();
}

// ---------------------------------------------------------------------------
// Main scaffold builder
// ---------------------------------------------------------------------------

void _createCleanFeature(
  Directory libDir,
  String className,
  String fileName,
  Logger logger,
) {
  final featureDir = Directory('${libDir.path}/features/$fileName');

  // 1. Folder skeleton
  for (final path in [
    'features/$fileName',
    'features/$fileName/data/datasources',
    'features/$fileName/data/repository_impl',
    'features/$fileName/data/models/request_models',
    'features/$fileName/data/models/response_models',
    'features/$fileName/domain/repositories',
    'features/$fileName/domain/usecases',
    'features/$fileName/domain/entities',
    'features/$fileName/presentation/$fileName/views',
    'features/$fileName/presentation/$fileName/viewmodels',
    'features/$fileName/presentation/$fileName/dependencies',
  ]) {
    Directory('${libDir.path}/$path').createSync(recursive: true);
    logger.success('📁 lib/$path');
  }

  // 2. Feature exports barrel (core imports only — feature exports appended later)
  _writeFile(
    '${featureDir.path}/${fileName}_exports.dart',
    _featureExportsCore(),
    logger,
    'lib/features/$fileName/${fileName}_exports.dart',
  );

  // 3. Domain — pure Dart, no GetX, no infrastructure
  _writeFile(
    '${featureDir.path}/domain/entities/${fileName}_entity.dart',
    _entityTemplate(className),
    logger,
    '  domain/entities/${fileName}_entity.dart',
  );

  _writeFile(
    '${featureDir.path}/domain/repositories/i_${fileName}_repository.dart',
    _repositoryInterfaceTemplate(className, fileName),
    logger,
    '  domain/repositories/i_${fileName}_repository.dart',
  );

  _writeFile(
    '${featureDir.path}/domain/usecases/${fileName}_usecase.dart',
    _usecaseTemplate(className, fileName),
    logger,
    '  domain/usecases/${fileName}_usecase.dart',
  );

  // 4. Data models — plain Dart, no imports needed
  _writeFile(
    '${featureDir.path}/data/models/request_models/${fileName}_params.dart',
    _paramsTemplate(className),
    logger,
    '  data/models/request_models/${fileName}_params.dart',
  );

  _writeFile(
    '${featureDir.path}/data/models/response_models/${fileName}_response.dart',
    _responseModelTemplate(className),
    logger,
    '  data/models/response_models/${fileName}_response.dart',
  );

  // 5. Data — infrastructure layer
  _writeFile(
    '${featureDir.path}/data/datasources/remote_${fileName}_datasource.dart',
    _datasourceTemplate(className, fileName),
    logger,
    '  data/datasources/remote_${fileName}_datasource.dart',
  );

  _writeFile(
    '${featureDir.path}/data/repository_impl/${fileName}_repository_impl.dart',
    _repositoryImplTemplate(className, fileName),
    logger,
    '  data/repository_impl/${fileName}_repository_impl.dart',
  );

  // 6. Presentation layer — all inside presentation/{fileName}/
  _writeFile(
    '${featureDir.path}/presentation/$fileName/views/${fileName}_view.dart',
    _viewTemplate(className, fileName),
    logger,
    '  presentation/$fileName/views/${fileName}_view.dart',
  );

  _writeFile(
    '${featureDir.path}/presentation/$fileName/viewmodels/${fileName}_viewmodel.dart',
    _viewmodelTemplate(className, fileName),
    logger,
    '  presentation/$fileName/viewmodels/${fileName}_viewmodel.dart',
  );

  _writeFile(
    '${featureDir.path}/presentation/$fileName/dependencies/${fileName}_binding.dart',
    _bindingTemplate(className, fileName),
    logger,
    '  presentation/$fileName/dependencies/${fileName}_binding.dart',
  );

  // 7. Append feature-specific exports to the barrel
  _appendFeatureExports(featureDir, fileName, logger);

  // 8. Register route
  _updateRoutes(libDir, fileName, className, logger);
}

void _writeFile(String path, String content, Logger logger, String label) {
  File(path)
    ..createSync(recursive: true)
    ..writeAsStringSync(content);
  logger.success('🧱 $label');
}

// ---------------------------------------------------------------------------
// Feature exports barrel
// ---------------------------------------------------------------------------

/// Core section — written first so the file exists before templates are created.
/// Feature-specific exports are appended after all files are created.
String _featureExportsCore() => '''// ---------------------------------------------------------------------------
// External packages re-exported for all files within this feature
// ---------------------------------------------------------------------------
export 'package:get/get.dart';
export 'package:fpdart/fpdart.dart';

// ---------------------------------------------------------------------------
// Core barrels — relative paths so this template works with any package name
// ---------------------------------------------------------------------------
export '../../core/shared/shared_exports.dart';
export '../../core/networks/networks_exports.dart';
export '../../core/widgets/widgets_exports.dart';
export '../../core/utils/utils_exports.dart';
export '../../core/constants/constants_exports.dart';
export '../../core/services/services_exports.dart';
export '../../core/theme/theme_exports.dart';
export '../../core/local_storage/local_storage_exports.dart';
export '../../core/middlewares/middlewares_exports.dart';
''';

void _appendFeatureExports(
    Directory featureDir, String fileName, Logger logger) {
  final exportsFile = File('${featureDir.path}/${fileName}_exports.dart');
  final featureSection = '''
// ---------------------------------------------------------------------------
// Feature — $fileName
// ---------------------------------------------------------------------------

// Domain
export 'domain/repositories/i_${fileName}_repository.dart';
export 'domain/usecases/${fileName}_usecase.dart';

// Data
export 'data/datasources/remote_${fileName}_datasource.dart';
export 'data/models/request_models/${fileName}_params.dart';
export 'data/models/response_models/${fileName}_response.dart';
export 'data/repository_impl/${fileName}_repository_impl.dart';

// Presentation — $fileName screen
export 'presentation/$fileName/dependencies/${fileName}_binding.dart';
export 'presentation/$fileName/viewmodels/${fileName}_viewmodel.dart';
export 'presentation/$fileName/views/${fileName}_view.dart';
''';
  exportsFile.writeAsStringSync(exportsFile.readAsStringSync() + featureSection);
  logger.success('📋 Updated: ${fileName}_exports.dart with feature exports');
}

// ---------------------------------------------------------------------------
// Domain templates
// ---------------------------------------------------------------------------

String _entityTemplate(String className) => '''class ${className}Entity {
  final String id;
  final String name;

  const ${className}Entity({required this.id, required this.name});
}
''';

/// Repository interface — domain layer.
/// Import depth from domain/repositories/ → 2 levels up to feature root.
String _repositoryInterfaceTemplate(String className, String fileName) =>
    '''import '../../${fileName}_exports.dart';

abstract interface class I${className}Repository {
  Future<Either<Failure, ${className}Response>> performAction({
    required ${className}Params params,
  });
}
''';

/// UseCase — domain layer, returns `Either<Failure, T>`.
/// Import depth from domain/usecases/ → 2 levels up to feature root.
String _usecaseTemplate(String className, String fileName) =>
    '''import '../../${fileName}_exports.dart';

class ${className}Usecase implements Usecase<${className}Response, ${className}Params> {
  final I${className}Repository repository;

  ${className}Usecase({required this.repository});

  @override
  Future<Either<Failure, ${className}Response>> call(${className}Params params) {
    return repository.performAction(params: params);
  }
}
''';

// ---------------------------------------------------------------------------
// Data model templates (plain Dart — no imports)
// ---------------------------------------------------------------------------

String _paramsTemplate(String className) => '''class ${className}Params {
  final String param1;
  final String param2;

  const ${className}Params({
    required this.param1,
    required this.param2,
  });

  Map<String, dynamic> toJson() => {
        'param1': param1,
        'param2': param2,
      };
}
''';

String _responseModelTemplate(String className) => '''class ${className}Response {
  final String id;
  final String message;
  final bool success;

  const ${className}Response({
    required this.id,
    required this.message,
    required this.success,
  });

  factory ${className}Response.fromJson(Map<String, dynamic> json) =>
      ${className}Response(
        id: json['id'] as String? ?? '',
        message: json['message'] as String? ?? '',
        success: json['success'] as bool? ?? false,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'message': message,
        'success': success,
      };
}
''';

// ---------------------------------------------------------------------------
// Data layer templates (infrastructure)
// ---------------------------------------------------------------------------

/// DataSource — imports feature barrel for BaseRemoteDatasource, DioHelper,
/// ApiEndPoints, params/response models (via barrel).
/// Import depth from data/datasources/ → 2 levels up to feature root.
String _datasourceTemplate(String className, String fileName) =>
    '''import '../../${fileName}_exports.dart';

abstract interface class IRemote${className}DataSource {
  Future<${className}Response> performAction({
    required ${className}Params params,
  });
}

class Remote${className}DataSourceImpl extends BaseRemoteDatasource
    implements IRemote${className}DataSource {
  Remote${className}DataSourceImpl({required super.dioHelper});

  @override
  Future<${className}Response> performAction({
    required ${className}Params params,
  }) async {
    return post(
      url: ApiEndPoints.${_toCamelCase(fileName)},
      parser: (json) => ${className}Response.fromJson(json as Map<String, dynamic>),
      body: params.toJson(),
    );
  }
}
''';

/// Repository implementation — BaseRepository.execute() wraps the datasource
/// call and maps AppException → Failure automatically.
/// Import depth from data/repository_impl/ → 2 levels up to feature root.
String _repositoryImplTemplate(String className, String fileName) =>
    '''import '../../${fileName}_exports.dart';

class ${className}RepositoryImpl extends BaseRepository
    implements I${className}Repository {
  final IRemote${className}DataSource dataSource;

  ${className}RepositoryImpl({required this.dataSource});

  @override
  Future<Either<Failure, ${className}Response>> performAction({
    required ${className}Params params,
  }) {
    return execute(
      call: () async => dataSource.performAction(params: params),
    );
  }
}
''';

// ---------------------------------------------------------------------------
// Presentation templates
// ---------------------------------------------------------------------------

/// View — `GetView<VM>`, uses UnfocusWrapper, CustomButton.
/// Import depth from presentation/{fileName}/views/ → 3 levels up to feature root.
String _viewTemplate(String className, String fileName) =>
    '''import 'package:flutter/material.dart';
import '../../../${fileName}_exports.dart';

class ${className}View extends GetView<${className}ViewModel> {
  const ${className}View({super.key});

  @override
  Widget build(BuildContext context) {
    return UnfocusWrapper(
      child: Scaffold(
        appBar: AppBar(title: const Text('$className')),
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

/// ViewModel — GetxController, injects UseCase, uses executeUseCase().
/// Import depth from presentation/{fileName}/viewmodels/ → 3 levels up.
String _viewmodelTemplate(String className, String fileName) =>
    '''import 'package:flutter/material.dart';
import '../../../${fileName}_exports.dart';

class ${className}ViewModel extends GetxController {
  final ${className}Usecase ${_toCamelCase(fileName)}Usecase;

  ${className}ViewModel({required this.${_toCamelCase(fileName)}Usecase});

  final RxBool isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    // Initialize here
  }

  Future<void> performAction() async {
    await executeUseCase(
      useCase: () => ${_toCamelCase(fileName)}Usecase.call(
        const ${className}Params(param1: '', param2: ''),
      ),
      loadingState: isLoading,
      onSuccess: (result) {
        // Handle success
      },
    );
  }

  @override
  void onClose() {
    super.onClose();
  }
}
''';

/// Binding — wires datasource → repository → usecase → viewmodel.
/// Import depth from presentation/{fileName}/dependencies/ → 3 levels up.
String _bindingTemplate(String className, String fileName) =>
    '''import '../../../${fileName}_exports.dart';

class ${className}Binding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<IRemote${className}DataSource>(
      () => Remote${className}DataSourceImpl(dioHelper: Get.find()),
    );
    Get.lazyPut<I${className}Repository>(
      () => ${className}RepositoryImpl(dataSource: Get.find()),
    );
    Get.lazyPut<${className}Usecase>(
      () => ${className}Usecase(repository: Get.find()),
    );
    Get.lazyPut<${className}ViewModel>(
      () => ${className}ViewModel(${_toCamelCase(fileName)}Usecase: Get.find()),
    );
  }
}
''';

// ---------------------------------------------------------------------------
// Route helpers
// ---------------------------------------------------------------------------

void _updateRoutes(
    Directory libDir, String fileName, String className, Logger logger) {
  final routesDir = Directory('${libDir.path}/routes')
    ..createSync(recursive: true);

  _updateRouteNames(
      File('${routesDir.path}/route_names.dart'), fileName, logger);
  _updateRoutesFile(
      File('${routesDir.path}/routes.dart'), fileName, className, logger);
}

void _updateRouteNames(File namesFile, String fileName, Logger logger) {
  if (!namesFile.existsSync()) {
    namesFile
      ..createSync(recursive: true)
      ..writeAsStringSync(
          '''/// Single source of truth for all route identifiers.
/// Values use path format (leading /) so they work directly with
/// GetX navigation AND GetPage.name — no duplication needed.
class RouteNames {
  static const String $fileName = '/$fileName';
}
''');
    logger.success('🧭 Created: lib/routes/route_names.dart');
    return;
  }

  var content = namesFile.readAsStringSync();
  if (content.contains("String $fileName")) {
    logger.warn('⚠️  "$fileName" already exists in route_names.dart');
    return;
  }

  final closingBrace = content.lastIndexOf('}');
  content = '${content.substring(0, closingBrace)}'
      "  static const String $fileName = '/$fileName';\n"
      '${content.substring(closingBrace)}';
  namesFile.writeAsStringSync(content);
  logger.success('🧭 Added "$fileName" to route_names.dart');
}

void _updateRoutesFile(
    File routesFile, String fileName, String className, Logger logger) {
  // From lib/routes/ → lib/features/{fileName}/presentation/{fileName}/...
  final viewImport =
      "../features/$fileName/presentation/$fileName/views/${fileName}_view.dart";
  final bindingImport =
      "../features/$fileName/presentation/$fileName/dependencies/${fileName}_binding.dart";

  if (!routesFile.existsSync()) {
    routesFile
      ..createSync(recursive: true)
      ..writeAsStringSync(
          '''import 'package:get/get.dart';
import 'route_names.dart';
import '$viewImport';
import '$bindingImport';

class AppRoutes {
  static final List<GetPage> routes = [
    GetPage(
      name: RouteNames.$fileName,
      page: () => const ${className}View(),
      binding: ${className}Binding(),
    ),
  ];

  static const String initialRoute = RouteNames.$fileName;
}
''');
    logger.success('🧭 Created: lib/routes/routes.dart');
    return;
  }

  var content = routesFile.readAsStringSync();
  if (content.contains('${className}View()') ||
      content.contains('RouteNames.$fileName,')) {
    logger.warn('⚠️  Route "$fileName" already exists in routes.dart');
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
      name: RouteNames.$fileName,
      page: () => const ${className}View(),
      binding: ${className}Binding(),
    ),''';

  final before = content.substring(0, listEnd).trimRight();
  final after = content.substring(listEnd);
  content = '$before\n$newPage\n  $after';
  routesFile.writeAsStringSync(content);
  logger.success('🧭 Added "$className" route to routes.dart');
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

String _toCamelCase(String text) {
  final words = text.split('_');
  if (words.isEmpty) return '';
  return words.first +
      words
          .skip(1)
          .map((w) =>
              w.isEmpty ? '' : '${w[0].toUpperCase()}${w.substring(1)}')
          .join('');
}
