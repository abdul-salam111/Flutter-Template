import 'dart:io';
import 'dart:convert';
import 'package:mason/mason.dart';

Future<void> run(HookContext context) async {
  final logger = context.logger;

  final currentDir = Directory.current;
  final libDir = Directory('${currentDir.path}/lib');

  // This brick always scaffolds the same hardcoded "signin" example into
  // a brand-new/empty project — it is not safe to run against a project
  // that already has a Clean Architecture feature, since (unlike
  // create_feature/add_screen) its route-file writes used to be
  // unconditional overwrites. Refuse rather than risk clobbering
  // route_names.dart/routes.dart content that already exists. For adding
  // further features once a project has this structure, use
  // create_feature instead.
  //
  // Only treats a subfolder as a "feature" if it actually has the
  // data/domain/presentation layering (matching create_feature's own
  // _detectArchitecture check) — a bare lib/features/splash/ (this
  // template's non-Clean-Architecture bootstrap screen) doesn't count,
  // so a genuinely fresh project isn't blocked by it.
  final featuresDir = Directory('${libDir.path}/features');
  if (featuresDir.existsSync()) {
    final hasCleanArchitectureFeature = featuresDir
        .listSync()
        .whereType<Directory>()
        .any((dir) =>
            Directory('${dir.path}/data').existsSync() &&
            Directory('${dir.path}/domain').existsSync() &&
            Directory('${dir.path}/presentation').existsSync());
    if (hasCleanArchitectureFeature) {
      logger.err(
        '❌ lib/features already has at least one Clean Architecture '
        'feature — flutter_architecture only bootstraps a brand-new/empty '
        'project. Use create_feature to add further features instead.',
      );
      exit(1);
    }
  }

  logger.info('🔧 Setting up Clean Architecture with GetX...');
  await _installGetXDependencies(logger);
  if (!libDir.existsSync()) {
    libDir.createSync(recursive: true);
  }

  _createCleanFeature(libDir, logger);

  logger.success('✅ Clean Architecture setup complete!');

  logger.info('''
📦 GetX packages have been added to your pubspec.yaml.
''');
}

Future<void> _installGetXDependencies(Logger logger) async {
  logger.info('📦 Installing GetX packages...');

  final pubspecFile = File('pubspec.yaml');
  if (!pubspecFile.existsSync()) {
    logger.err('❌ pubspec.yaml not found in current directory.');
    return;
  }

  String content = await pubspecFile.readAsString();

  bool hasGet = false;

  final lines = content.split('\n');
  bool inDependenciesSection = false;

  for (int i = 0; i < lines.length; i++) {
    final line = lines[i].trim();

    if (line == 'dependencies:') {
      inDependenciesSection = true;
      continue;
    }

    if (line == 'dev_dependencies:' ||
        (line.isNotEmpty &&
            !lines[i].startsWith('  ') &&
            !lines[i].startsWith('\t') &&
            inDependenciesSection)) {
      inDependenciesSection = false;
    }

    if (inDependenciesSection) {
      if (line.contains('get:')) hasGet = true;
    }
  }

  final packagesToAdd = <String>[];
  if (!hasGet) packagesToAdd.add('  get: ^4.6.6');

  if (packagesToAdd.isEmpty) {
    logger.info('✅ All GetX packages are already installed');
    return;
  }

  logger.info('📦 Adding missing packages: ${packagesToAdd.length} package(s)');

  final backupFile = File('pubspec.yaml.backup');
  await backupFile.writeAsString(content);
  logger.info('📋 Created backup: pubspec.yaml.backup');

  final updatedLines = <String>[];
  inDependenciesSection = false;
  bool packagesAdded = false;

  for (int i = 0; i < lines.length; i++) {
    final line = lines[i];
    updatedLines.add(line);

    final trimmedLine = line.trim();

    if (trimmedLine == 'dependencies:') {
      inDependenciesSection = true;
      continue;
    }

    if (inDependenciesSection && !packagesAdded) {
      if (i + 1 < lines.length) {
        final nextLine = lines[i + 1];
        final trimmedNextLine = nextLine.trim();

        if (trimmedNextLine == 'dev_dependencies:' ||
            (trimmedNextLine.isNotEmpty &&
                !nextLine.startsWith('  ') &&
                !nextLine.startsWith('\t'))) {
          for (final package in packagesToAdd) {
            updatedLines.add(package);
          }
          packagesAdded = true;
        }
      } else {
        for (final package in packagesToAdd) {
          updatedLines.add(package);
        }
        packagesAdded = true;
      }
    }
  }

  final updatedContent = updatedLines.join('\n');
  await pubspecFile.writeAsString(updatedContent);
  logger.success('✅ Added packages to pubspec.yaml');

  for (final package in packagesToAdd) {
    logger.info('   + $package');
  }

  logger.info('\n🔄 Running flutter pub get...');
  try {
    final process =
        await Process.start('flutter', ['pub', 'get'], runInShell: true);

    // Stream output in real-time
    process.stdout.transform(utf8.decoder).listen((data) {
      final output = data.trim();
      if (output.isNotEmpty) {
        logger.info(output);
      }
    });

    process.stderr.transform(utf8.decoder).listen((data) {
      final output = data.trim();
      if (output.isNotEmpty) {
        logger.err(output);
      }
    });

    final exitCode = await process.exitCode;
    if (exitCode == 0) {
      logger.success('✅ Dependencies installed successfully');
      // Delete backup
      if (backupFile.existsSync()) {
        backupFile.deleteSync();
      }
    } else {
      logger.err('❌ Failed to install dependencies');
      logger.warn('⚠️  Restoring original pubspec.yaml from backup...');
      await pubspecFile.writeAsString(content);
      logger.info('Please run "flutter pub get" manually.');
    }
  } catch (e) {
    logger.err('❌ Error running flutter pub get: $e');
    logger.warn('⚠️  Restoring original pubspec.yaml from backup...');
    await pubspecFile.writeAsString(content);
    logger.info('Please run "flutter pub get" manually.');
  }
}

// ------------------------------------------------------------------
// 🧩 CLEAN FEATURE-BASED (with GetX)
// ------------------------------------------------------------------
void _createCleanFeature(Directory libDir, Logger logger) {
  const featureName = 'signin';
  final featureDir = Directory('${libDir.path}/features/$featureName');
  final dataFolders = [
    'datasources',
    'repository_impl',
    'models',
    'models/request_models',
    'models/response_models',
  ];
  final domainFolders = ['repositories', 'usecases', 'entities'];
  // Nested under presentation/$featureName/, matching create_feature's
  // and add_screen's shape — NOT flat presentation/{views,viewmodels,...}
  // — so a screen added later via add_screen (or removed via
  // remove_screen/remove_feature, which discover screens by listing
  // presentation/*/) sees a consistent shape.
  final presentationFolders = ['views', 'widgets', 'viewmodels', 'dependencies'];

  // ✅ Create root structure
  for (var folder in [
    'features',
    'features/$featureName',
    'features/$featureName/data',
    'features/$featureName/domain',
    'features/$featureName/presentation',
    'features/$featureName/presentation/$featureName',
  ]) {
    Directory('${libDir.path}/$folder').createSync(recursive: true);
    logger.success('📁 Created: lib/$folder');
  }

  // ✅ Create data layer
  for (var folder in dataFolders) {
    Directory('${featureDir.path}/data/$folder').createSync(recursive: true);
    logger.success('📁 Created: lib/features/$featureName/data/$folder');
  }

  // ✅ Create domain layer
  for (var folder in domainFolders) {
    Directory('${featureDir.path}/domain/$folder').createSync(recursive: true);
    logger.success('📁 Created: lib/features/$featureName/domain/$folder');
  }

  // ✅ Create presentation layer (nested under presentation/$featureName/)
  for (var folder in presentationFolders) {
    Directory('${featureDir.path}/presentation/$featureName/$folder')
        .createSync(recursive: true);
    logger.success(
        '📁 Created: lib/features/$featureName/presentation/$featureName/$folder');
  }

  // Feature barrel first, so every generated file below can import it —
  // matches create_feature's own core-section-first approach.
  _createFeatureExportsCore(featureDir, featureName, logger);

  // Create GetX files for clean architecture
  _createGetXFiles(featureDir, featureName, logger);

  _appendFeatureExports(featureDir, featureName, logger);

  // ✅ Wire into route_names.dart / routes.dart (splices into existing
  // content if present, creates fresh otherwise — never a blind
  // overwrite).
  const className = 'Signin';
  _updateRoutes(libDir, featureName, className, logger);
}

// ------------------------------------------------------------------
// 🧩 Feature barrel — same shape create_feature generates
// ------------------------------------------------------------------
void _createFeatureExportsCore(
  Directory featureDir,
  String featureName,
  Logger logger,
) {
  final exportsFile = File('${featureDir.path}/${featureName}_exports.dart');
  exportsFile
    ..createSync(recursive: true)
    ..writeAsStringSync('''// ---------------------------------------------------------------------------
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
''');
  logger.success('📋 Created: ${featureName}_exports.dart');
}

void _appendFeatureExports(
  Directory featureDir,
  String featureName,
  Logger logger,
) {
  final exportsFile = File('${featureDir.path}/${featureName}_exports.dart');
  final featureSection = '''
// ---------------------------------------------------------------------------
// Feature — $featureName
// ---------------------------------------------------------------------------

// Domain
export 'domain/repositories/${featureName}_repository.dart';
export 'domain/usecases/${featureName}_usecase.dart';

// Data
export 'data/models/request_models/login_user_by_id.dart';
export 'data/models/response_models/user_token.dart';
export 'data/datasources/remote_${featureName}_datasource.dart';
export 'data/repository_impl/${featureName}_repository_impl.dart';

// Presentation — $featureName screen
export 'presentation/$featureName/dependencies/${featureName}_binding.dart';
export 'presentation/$featureName/viewmodels/${featureName}_viewmodel.dart';
export 'presentation/$featureName/views/${featureName}_view.dart';
''';
  exportsFile.writeAsStringSync(
    exportsFile.readAsStringSync() + featureSection,
  );
  logger.success('📋 Updated: ${featureName}_exports.dart with feature exports');
}

// ------------------------------------------------------------------
// 🧩 Create GetX-specific files for Clean Architecture
// ------------------------------------------------------------------
void _createGetXFiles(Directory featureDir, String featureName, Logger logger) {
  final presoDir = '${featureDir.path}/presentation/$featureName';

  // ✅ Example View File (using GetView)
  File('$presoDir/views/${featureName}_view.dart')
    ..createSync(recursive: true)
    ..writeAsStringSync('''import 'package:flutter/material.dart';
import '../../../${featureName}_exports.dart';

class SigninView extends GetView<SigninViewModel> {
  const SigninView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Sign In')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const SizedBox(height: 20),
            CustomTextFormField(
              label: "Email",
              hintText: "Enter your email",
              controller: controller.emailController,
            ),
            const SizedBox(height: 20),
            CustomTextFormField(
              controller: controller.passwordController,
              label: "Password",
              hintText: "Enter your password",
              obscureText: true,
            ),

            const SizedBox(height: 10),
            Obx(
              () => CustomButton(
                text: "Login",
                onPressed: controller.signinUserById,
                isLoading: controller.isLoading.value,
              ),
            ),
          ],
        ),
      ).withPadding(const EdgeInsets.all(16)),
    );
  }
}
''');
  logger.success(
      '🧱 Created: lib/features/$featureName/presentation/$featureName/views/${featureName}_view.dart');

  // ✅ ViewModel (GetX Controller) - Updated to use UseCase
  File('$presoDir/viewmodels/${featureName}_viewmodel.dart')
    ..createSync(recursive: true)
    ..writeAsStringSync('''import 'package:flutter/material.dart';

import '../../../${featureName}_exports.dart';

class SigninViewModel extends GetxController {
  final SigninUsecase signinUsecase;

  SigninViewModel({required this.signinUsecase});
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  final Rx<UserToken> data = UserToken().obs;
  final RxBool isLoading = false.obs;

  Future<void> signinUserById() async {
    await executeUseCase(
      useCase: () => signinUsecase.call(
        LoginUserById(
          uid: emailController.text.trim(),
          password: passwordController.text.trim(),
        ),
      ),
      loadingState: isLoading,
      onSuccess: (result) {
        data.value = result;
      },
    );
  }

  @override
  void onClose() {
    // Clean up resources
    super.onClose();
  }
}
''');
  logger.success(
      '🧱 Created: lib/features/$featureName/presentation/$featureName/viewmodels/${featureName}_viewmodel.dart');

  // ✅ Dependencies Binding - Updated to include UseCase
  File('$presoDir/dependencies/${featureName}_binding.dart')
    ..createSync(recursive: true)
    ..writeAsStringSync('''import '../../../${featureName}_exports.dart';

class SigninBinding extends Bindings {
  @override
  void dependencies() {
    // DataSource - pass DioHelper instance
    Get.lazyPut<IRemoteSigninDataSource>(
      () => RemoteSigninDataSourceImpl(dioHelper: Get.find()),
    );

    // Repository
    Get.lazyPut<ISigninRepository>(
      () => SigninRepositoryImpl(dataSource: Get.find()),
    );

    // UseCase
    Get.lazyPut<SigninUsecase>(
      () => SigninUsecase(repository: Get.find()),
    );

    // ViewModel/Controller
    Get.lazyPut<SigninViewModel>(
      () => SigninViewModel(signinUsecase: Get.find()),
    );
  }
}
''');
  logger.success(
      '🧱 Created: lib/features/$featureName/presentation/$featureName/dependencies/${featureName}_binding.dart');

  // ✅ Request/response models — plain Dart classes (not Freezed), same
  // reasoning as create_feature's own generated models: no build_runner
  // step required before the bootstrapped project compiles. These used
  // to be silently assumed to already exist (this brick's generated
  // datasource/repository/usecase reference UserToken/LoginUserById
  // without ever creating them) — a project with no other feature
  // already defining them would fail to compile.
  File('${featureDir.path}/data/models/request_models/login_user_by_id.dart')
    ..createSync(recursive: true)
    ..writeAsStringSync('''class LoginUserById {
  final String? uid;
  final String? password;

  const LoginUserById({this.uid, this.password});

  Map<String, dynamic> toJson() => {
        'uid': uid,
        'password': password,
      };
}
''');
  logger.success(
      '🧱 Created: lib/features/$featureName/data/models/request_models/login_user_by_id.dart');

  File('${featureDir.path}/data/models/response_models/user_token.dart')
    ..createSync(recursive: true)
    ..writeAsStringSync('''class UserToken {
  final String? accessToken;
  final String? tokenType;
  final String? refreshToken;

  const UserToken({this.accessToken, this.tokenType, this.refreshToken});

  factory UserToken.fromJson(Map<String, dynamic> json) => UserToken(
        accessToken: json['access_token'] as String?,
        tokenType: json['token_type'] as String?,
        refreshToken: json['refresh_token'] as String?,
      );
}
''');
  logger.success(
      '🧱 Created: lib/features/$featureName/data/models/response_models/user_token.dart');

  // ✅ DataSource with Interface + Implementation extending BaseRemoteDataSource
  File('${featureDir.path}/data/datasources/remote_${featureName}_datasource.dart')
    ..createSync(recursive: true)
    ..writeAsStringSync('''import '../../${featureName}_exports.dart';

abstract interface class IRemoteSigninDataSource {
  Future<UserToken> loginUserById({required LoginUserById loginUserById});
}

class RemoteSigninDataSourceImpl extends BaseRemoteDatasource
    implements IRemoteSigninDataSource {
  RemoteSigninDataSourceImpl({required super.dioHelper});

  @override
  Future<UserToken> loginUserById({
    required LoginUserById loginUserById,
  }) async {
    return post(
      url: ApiEndPoints.loginByUid,
      parser: (json) => UserToken.fromJson(json),
      body: loginUserById.toJson(),
    );
  }
}
''');
  logger.success(
      '🧱 Created: lib/features/$featureName/data/datasources/remote_${featureName}_datasource.dart');

  // ✅ Example Entity
  File('${featureDir.path}/domain/entities/${featureName}_entity.dart')
    ..createSync(recursive: true)
    ..writeAsStringSync('''class SigninEntity {
  final String id;
  final String title;

  SigninEntity({required this.id, required this.title});
}
''');
  logger.success(
      '🧱 Created: lib/features/$featureName/domain/entities/${featureName}_entity.dart');

  // ✅ UseCase with dynamic params and return type
  File('${featureDir.path}/domain/usecases/${featureName}_usecase.dart')
    ..createSync(recursive: true)
    ..writeAsStringSync('''import '../../${featureName}_exports.dart';

class SigninUsecase implements Usecase<UserToken, LoginUserById> {
  final ISigninRepository repository;

  SigninUsecase({required this.repository});

  @override
  Future<Either<Failure, UserToken>> call(LoginUserById loginUserById) {
    return repository.signinUserById(loginUserById: loginUserById);
  }
}
''');
  logger.success(
      '🧱 Created: lib/features/$featureName/domain/usecases/${featureName}_usecase.dart');

  // ✅ Example Repository Interface
  File('${featureDir.path}/domain/repositories/${featureName}_repository.dart')
    ..createSync(recursive: true)
    ..writeAsStringSync('''import '../../${featureName}_exports.dart';

abstract interface class ISigninRepository {
  Future<Either<Failure, UserToken>> signinUserById({
    required LoginUserById loginUserById,
  });
}
''');
  logger.success(
      '🧱 Created: lib/features/$featureName/domain/repositories/${featureName}_repository.dart');

  // ✅ Example Repository Implementation
  File('${featureDir.path}/data/repository_impl/${featureName}_repository_impl.dart')
    ..createSync(recursive: true)
    ..writeAsStringSync('''import '../../${featureName}_exports.dart';

class SigninRepositoryImpl extends BaseRepository implements ISigninRepository {
  final IRemoteSigninDataSource dataSource;

  SigninRepositoryImpl({required this.dataSource});

  @override
  Future<Either<Failure, UserToken>> signinUserById({
    required LoginUserById loginUserById,
  }) {
    return execute(
      call: () => dataSource.loginUserById(loginUserById: loginUserById),
    );
  }
}
''');
  logger.success(
      '🧱 Created: lib/features/$featureName/data/repository_impl/${featureName}_repository_impl.dart');
}

// ------------------------------------------------------------------
// 🧩 Wire into route_names.dart / routes.dart
//
// Identical to create_feature's own _updateRoutes/_updateRouteNames/
// _updateRoutesFile/_addImport — duplicated here the same way
// create_feature/add_screen already duplicate this logic between each
// other, since each brick's hooks are an isolated package. Reusing the
// exact same splicing logic (rather than the old unconditional
// File.writeAsStringSync overwrite this function used to do) means this
// brick is now safe to run even if route_names.dart/routes.dart already
// exist with unrelated content.
// ------------------------------------------------------------------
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
