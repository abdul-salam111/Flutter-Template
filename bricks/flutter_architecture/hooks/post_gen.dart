import 'dart:io';
import 'dart:convert';
import 'package:mason/mason.dart';

Future<void> run(HookContext context) async {
  final logger = context.logger;

  logger.info('🔧 Setting up Clean Architecture with Riverpod...');

  await _installRiverpodDependencies(logger);

  final currentDir = Directory.current;
  final libDir = Directory('${currentDir.path}/lib');
  if (!libDir.existsSync()) {
    libDir.createSync(recursive: true);
  }

  _createCleanFeature(libDir, logger);

  logger.success('✅ Clean Architecture with Riverpod setup complete!');
  logger.info(
    '\n📦 Run `dart run build_runner build --delete-conflicting-outputs` '
    'to generate the new providers, then wire `ProviderScope` + '
    '`appRouterProvider` into main.dart.',
  );
}

// ------------------------------------------------------------------
// 🧩 Install Riverpod Dependencies
// ------------------------------------------------------------------
Future<void> _installRiverpodDependencies(Logger logger) async {
  logger.info('📦 Installing Riverpod packages...');

  final pubspecFile = File('pubspec.yaml');
  if (!pubspecFile.existsSync()) {
    logger.err('❌ pubspec.yaml not found in current directory.');
    return;
  }

  final content = await pubspecFile.readAsString();

  final dependenciesToAdd = _packagesMissingFromSection(content, 'dependencies:', {
    'flutter_riverpod': '  flutter_riverpod: ^3.0.0',
    'riverpod_annotation': '  riverpod_annotation: ^3.0.0',
    'equatable': '  equatable: ^2.1.0',
    'go_router': '  go_router: ^17.0.0',
  });

  final devDependenciesToAdd = _packagesMissingFromSection(content, 'dev_dependencies:', {
    'riverpod_generator': '  riverpod_generator: ^3.0.0',
    'build_runner': '  build_runner: ^2.8.0',
    'custom_lint': '  custom_lint: ^0.8.0',
    'riverpod_lint': '  riverpod_lint: ^3.0.0',
  });

  if (dependenciesToAdd.isEmpty && devDependenciesToAdd.isEmpty) {
    logger.info('✅ All packages are already installed');
    return;
  }

  logger.info(
    '📦 Adding ${dependenciesToAdd.length + devDependenciesToAdd.length} package(s)',
  );

  final backupFile = File('pubspec.yaml.backup');
  await backupFile.writeAsString(content);

  var updatedContent = content;
  if (dependenciesToAdd.isNotEmpty) {
    updatedContent =
        _insertIntoSection(updatedContent, 'dependencies:', dependenciesToAdd);
  }
  if (devDependenciesToAdd.isNotEmpty) {
    updatedContent =
        _insertIntoSection(updatedContent, 'dev_dependencies:', devDependenciesToAdd);
  }

  await pubspecFile.writeAsString(updatedContent);
  logger.success('✅ Added packages to pubspec.yaml');

  logger.info('\n🔄 Running flutter pub get...');
  try {
    final process =
        await Process.start('flutter', ['pub', 'get'], runInShell: true);

    process.stdout.transform(utf8.decoder).listen((data) {
      final output = data.trim();
      if (output.isNotEmpty) logger.info(output);
    });

    process.stderr.transform(utf8.decoder).listen((data) {
      final output = data.trim();
      if (output.isNotEmpty) logger.err(output);
    });

    final exitCode = await process.exitCode;
    if (exitCode == 0) {
      logger.success('✅ Dependencies installed successfully');
      if (backupFile.existsSync()) backupFile.deleteSync();
    } else {
      logger.err('❌ Failed to install dependencies');
      await pubspecFile.writeAsString(content);
      logger.info('Please run "flutter pub get" manually.');
    }
  } catch (e) {
    logger.err('❌ Error running flutter pub get: $e');
    await pubspecFile.writeAsString(content);
    logger.info('Please run "flutter pub get" manually.');
  }
}

/// Returns the lines (from [candidates], keyed by package name) for
/// packages not already present anywhere inside the named top-level
/// [sectionHeader] (e.g. `dependencies:`).
List<String> _packagesMissingFromSection(
  String content,
  String sectionHeader,
  Map<String, String> candidates,
) {
  final lines = content.split('\n');
  var inSection = false;
  final present = <String>{};

  for (final rawLine in lines) {
    final line = rawLine.trim();
    if (line == sectionHeader) {
      inSection = true;
      continue;
    }
    if (inSection &&
        line.isNotEmpty &&
        !rawLine.startsWith('  ') &&
        !rawLine.startsWith('\t')) {
      inSection = false;
    }
    if (inSection) {
      for (final package in candidates.keys) {
        if (line.contains('$package:')) present.add(package);
      }
    }
  }

  return [
    for (final entry in candidates.entries)
      if (!present.contains(entry.key)) entry.value,
  ];
}

/// Inserts [packageLines] right before the named top-level [sectionHeader]
/// ends (either the next top-level key, or EOF).
String _insertIntoSection(String content, String sectionHeader, List<String> packageLines) {
  final lines = content.split('\n');
  final updatedLines = <String>[];
  var inSection = false;
  var inserted = false;

  for (var i = 0; i < lines.length; i++) {
    final line = lines[i];
    updatedLines.add(line);
    final trimmed = line.trim();

    if (trimmed == sectionHeader) {
      inSection = true;
      continue;
    }

    if (inSection && !inserted) {
      final isLastLine = i + 1 >= lines.length;
      final nextLine = isLastLine ? null : lines[i + 1];
      final nextIsTopLevel = nextLine == null ||
          (nextLine.trim().isNotEmpty &&
              !nextLine.startsWith('  ') &&
              !nextLine.startsWith('\t'));

      if (nextIsTopLevel) {
        updatedLines.addAll(packageLines);
        inserted = true;
      }
    }
  }

  return updatedLines.join('\n');
}

// ------------------------------------------------------------------
// 🧩 Create Clean Feature Scaffold (signin)
// ------------------------------------------------------------------
void _createCleanFeature(Directory libDir, Logger logger) {
  const featureName = 'signin';
  const screenName = 'signin';
  final featureDir = Directory('${libDir.path}/features/$featureName');

  // Create top-level directories
  for (var folder in [
    'features',
    'features/$featureName',
    'features/$featureName/data',
    'features/$featureName/domain',
    'features/$featureName/presentation',
  ]) {
    Directory('${libDir.path}/$folder').createSync(recursive: true);
    logger.success('📁 Created: lib/$folder');
  }

  // Data layer folders
  for (var folder in [
    'datasources/${featureName}_remote_datasource',
    'repositories_impl',
    'models/request_models',
    'models/response_models',
  ]) {
    Directory('${featureDir.path}/data/$folder').createSync(recursive: true);
    logger.success('📁 Created: lib/features/$featureName/data/$folder');
  }

  // Domain layer folders
  for (var folder in ['repositories', 'usecases', 'entities']) {
    Directory('${featureDir.path}/domain/$folder').createSync(recursive: true);
    logger.success('📁 Created: lib/features/$featureName/domain/$folder');
  }

  // Presentation layer — screen subfolder pattern: presentation/<screen>/providers|views
  for (var folder in ['$screenName/providers', '$screenName/views']) {
    Directory('${featureDir.path}/presentation/$folder')
        .createSync(recursive: true);
    logger.success(
        '📁 Created: lib/features/$featureName/presentation/$folder');
  }

  _createDomainFiles(featureDir, logger);
  _createDataFiles(featureDir, logger);
  _createPresentationFiles(featureDir, screenName, logger);
  _createFeatureBarrel(featureDir, featureName, screenName, logger);
  _createRouteFiles(libDir, featureName, screenName, 'SignIn', logger);
  _createFeatureProviders(libDir, featureName, logger);
}

// ------------------------------------------------------------------
// 🧩 Domain Layer Files
// ------------------------------------------------------------------
void _createDomainFiles(Directory featureDir, Logger logger) {
  // Entity
  File('${featureDir.path}/domain/entities/signin_entity.dart')
    ..createSync(recursive: true)
    ..writeAsStringSync('''import 'package:equatable/equatable.dart';

class SigninEntity extends Equatable {
  final String accessToken;
  final String? refreshToken;
  final String? tokenType;

  const SigninEntity({
    required this.accessToken,
    this.refreshToken,
    this.tokenType,
  });

  @override
  List<Object?> get props => [accessToken, refreshToken, tokenType];
}
''');
  logger.success('🧱 Created: domain/entities/signin_entity.dart');

  // Params (domain-level input to usecase — keeps usecase free of request models)
  File('${featureDir.path}/domain/entities/signin_params.dart')
    ..createSync(recursive: true)
    ..writeAsStringSync('''class SignInParams {
  final String uid;
  final String password;

  const SignInParams({required this.uid, required this.password});
}
''');
  logger.success('🧱 Created: domain/entities/signin_params.dart');

  // Repository interface
  File('${featureDir.path}/domain/repositories/signin_repository.dart')
    ..createSync(recursive: true)
    ..writeAsStringSync('''import '../../../../core/shared/shared_exports.dart';
import '../entities/signin_entity.dart';
import '../entities/signin_params.dart';

abstract interface class ISigninRepository {
  Future<Either<Failure, SigninEntity>> signInById(SignInParams params);
}
''');
  logger.success('🧱 Created: domain/repositories/signin_repository.dart');

  // Usecase
  File('${featureDir.path}/domain/usecases/signin_usecase.dart')
    ..createSync(recursive: true)
    ..writeAsStringSync('''import '../../../../core/shared/shared_exports.dart';
import '../entities/signin_entity.dart';
import '../entities/signin_params.dart';
import '../repositories/signin_repository.dart';

class SignInUsecase implements Usecase<SigninEntity, SignInParams> {
  final ISigninRepository _repository;

  SignInUsecase({required ISigninRepository repository})
      : _repository = repository;

  @override
  Future<Either<Failure, SigninEntity>> call(SignInParams params) =>
      _repository.signInById(params);
}
''');
  logger.success('🧱 Created: domain/usecases/signin_usecase.dart');
}

// ------------------------------------------------------------------
// 🧩 Data Layer Files
// ------------------------------------------------------------------
void _createDataFiles(Directory featureDir, Logger logger) {
  // Datasource interface + implementation
  File(
      '${featureDir.path}/data/datasources/signin_remote_datasource/signin_remote_datasource.dart',)
    ..createSync(recursive: true)
    ..writeAsStringSync('''import '../../../../../core/constants/const_exports.dart';
import '../../../../../core/shared/shared_exports.dart';
import '../../../domain/entities/signin_entity.dart';

abstract interface class ISigninRemoteDatasource {
  Future<SigninEntity> signInById({
    required String uid,
    required String password,
  });
}

class SigninRemoteDatasourceImpl extends BaseRemoteDatasource
    implements ISigninRemoteDatasource {
  SigninRemoteDatasourceImpl({required super.dioHelper});

  @override
  Future<SigninEntity> signInById({
    required String uid,
    required String password,
  }) async {
    return post(
      url: ApiEndPoints.loginByUid,
      parser: (json) {
        final map = json as Map<String, dynamic>;
        return SigninEntity(
          accessToken: map['access_token'] as String? ?? '',
          refreshToken: map['refresh_token'] as String?,
          tokenType: map['token_type'] as String?,
        );
      },
      body: {'uid': uid, 'password': password},
    );
  }
}
''');
  logger.success(
      '🧱 Created: data/datasources/signin_remote_datasource/signin_remote_datasource.dart');

  // Repository implementation
  File('${featureDir.path}/data/repositories_impl/signin_repository_impl.dart')
    ..createSync(recursive: true)
    ..writeAsStringSync('''import '../../../../core/shared/shared_exports.dart';
import '../datasources/signin_remote_datasource/signin_remote_datasource.dart';
import '../../domain/entities/signin_entity.dart';
import '../../domain/entities/signin_params.dart';
import '../../domain/repositories/signin_repository.dart';

class SigninRepositoryImpl extends BaseRepository implements ISigninRepository {
  final ISigninRemoteDatasource _dataSource;

  SigninRepositoryImpl({required ISigninRemoteDatasource dataSource})
      : _dataSource = dataSource;

  @override
  Future<Either<Failure, SigninEntity>> signInById(SignInParams params) =>
      execute(
        call: () => _dataSource.signInById(
          uid: params.uid,
          password: params.password,
        ),
      );
}
''');
  logger.success(
      '🧱 Created: data/repositories_impl/signin_repository_impl.dart');
}

// ------------------------------------------------------------------
// 🧩 Presentation Layer Files
// ------------------------------------------------------------------
void _createPresentationFiles(
    Directory featureDir, String screenName, Logger logger) {
  final providersPath = '${featureDir.path}/presentation/$screenName/providers';
  final viewsPath = '${featureDir.path}/presentation/$screenName/views';

  // State — form fields + one async submission (SignInFormState shape).
  File('$providersPath/signin_state.dart')
    ..createSync(recursive: true)
    ..writeAsStringSync('''import 'package:equatable/equatable.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../domain/entities/signin_entity.dart';

class SignInFormState extends Equatable {
  final String email;
  final String password;
  final AsyncValue<SigninEntity>? submission;

  const SignInFormState({this.email = '', this.password = '', this.submission});

  SignInFormState copyWith({
    String? email,
    String? password,
    AsyncValue<SigninEntity>? submission,
  }) {
    return SignInFormState(
      email: email ?? this.email,
      password: password ?? this.password,
      submission: submission ?? this.submission,
    );
  }

  @override
  List<Object?> get props => [email, password, submission];
}
''');
  logger.success(
      '🧱 Created: presentation/$screenName/providers/signin_state.dart');

  // Controller
  File('$providersPath/signin_provider.dart')
    ..createSync(recursive: true)
    ..writeAsStringSync('''import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../../../core/shared/presentation/usecase/execute_usecase.dart';
import '../../../signin_providers.dart';
import '../../../domain/entities/signin_params.dart';
import 'signin_state.dart';

part 'signin_provider.g.dart';

@riverpod
class SigninController extends _\$SigninController {
  @override
  SignInFormState build() => const SignInFormState();

  void emailChanged(String email) => state = state.copyWith(email: email);
  void passwordChanged(String password) => state = state.copyWith(password: password);

  Future<void> submit() async {
    state = state.copyWith(submission: const AsyncValue.loading());
    final usecase = ref.read(signInUsecaseProvider);
    final result = await executeUsecase(
      () => usecase(SignInParams(uid: state.email, password: state.password)),
    );
    state = state.copyWith(submission: result);
  }
}
''');
  logger.success(
      '🧱 Created: presentation/$screenName/providers/signin_provider.dart');

  // View
  File('$viewsPath/signin_view.dart')
    ..createSync(recursive: true)
    ..writeAsStringSync('''import 'package:flutter/material.dart';
import '../../../../../core/shared/shared_exports.dart';
import '../../../../../core/widgets/widgets_exports.dart';
import '../../../../../core/utils/utils_exports.dart';
import '../providers/signin_provider.dart';
import '../providers/signin_state.dart';

class SignInView extends ConsumerWidget {
  const SignInView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return const _SignInBody();
  }
}

class _SignInBody extends ConsumerStatefulWidget {
  const _SignInBody();

  @override
  ConsumerState<_SignInBody> createState() => _SignInBodyState();
}

class _SignInBodyState extends ConsumerState<_SignInBody> {
  final _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    ref.listen<SignInFormState>(signinControllerProvider, (previous, next) {
      final submission = next.submission;
      if (submission == null || submission == previous?.submission) return;

      submission.when(
        loading: () {},
        data: (_) {
          AppToastsUtils.showSuccessTop(context, 'You have logged in successfully!');
        },
        error: (error, stackTrace) {
          if (error is! Failure) return;
          AppToastsUtils.showErrorTop(context, AppFailureMapper.map(error).message);
        },
      );
    });

    final isLoading = ref.watch(
      signinControllerProvider.select((s) => s.submission?.isLoading ?? false),
    );

    return UnfocusWrapper(
      child: Scaffold(
        appBar: CustomAppBar(title: 'Sign In'),
        body: Center(
          child: Form(
            key: _formKey,
            child: ListView(
              children: [
                const AppLogo(),
                heightBox(context.screenHeight * 0.1),
                Consumer(
                  builder: (context, ref, _) {
                    ref.watch(signinControllerProvider.select((s) => s.email));
                    return CustomTextFormField(
                      prefixIcon: Iconsax.sms,
                      label: 'Email',
                      keyboardType: TextInputType.emailAddress,
                      hintText: 'Enter your email',
                      onChanged: (email) =>
                          ref.read(signinControllerProvider.notifier).emailChanged(email),
                    );
                  },
                ),
                heightBox(16),
                Consumer(
                  builder: (context, ref, _) {
                    ref.watch(signinControllerProvider.select((s) => s.password));
                    return CustomTextFormField(
                      onChanged: (password) => ref
                          .read(signinControllerProvider.notifier)
                          .passwordChanged(password),
                      obscureText: true,
                      prefixIcon: Iconsax.lock,
                      label: 'Password',
                      hintText: 'Enter your password',
                      keyboardType: TextInputType.visiblePassword,
                    );
                  },
                ),
                heightBox(context.screenHeight * 0.05),
                CustomButton(
                  isLoading: isLoading,
                  label: 'Sign In',
                  onPressed: () {
                    if (_formKey.currentState!.validate()) {
                      ref.read(signinControllerProvider.notifier).submit();
                    }
                  },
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
  logger.success('🧱 Created: presentation/$screenName/views/signin_view.dart');
}

// ------------------------------------------------------------------
// 🧩 Feature Barrel Export
// ------------------------------------------------------------------
void _createFeatureBarrel(Directory featureDir, String featureName,
    String screenName, Logger logger) {
  File('${featureDir.path}/${featureName}_exports.dart')
    ..createSync(recursive: true)
    ..writeAsStringSync('''// Signin feature barrel — public API of this feature.

// Domain
export 'domain/entities/signin_entity.dart';
export 'domain/entities/signin_params.dart';
export 'domain/repositories/signin_repository.dart';
export 'domain/usecases/signin_usecase.dart';

// Data
export 'data/datasources/signin_remote_datasource/signin_remote_datasource.dart';
export 'data/repositories_impl/signin_repository_impl.dart';

// Providers — DataSource/Repository/Usecase chain
export 'signin_providers.dart';

// Presentation — $screenName screen
export 'presentation/$screenName/providers/signin_provider.dart';
export 'presentation/$screenName/providers/signin_state.dart';
export 'presentation/$screenName/views/signin_view.dart';
''');
  logger.success('🧱 Created: ${featureName}_exports.dart');
}

// ------------------------------------------------------------------
// 🧩 Route Files
// ------------------------------------------------------------------
void _createRouteFiles(Directory libDir, String featureName, String screenName,
    String className, Logger logger) {
  final routesDir = Directory('${libDir.path}/routes');
  if (!routesDir.existsSync()) {
    routesDir.createSync(recursive: true);
  }

  File('${routesDir.path}/route_paths.dart').writeAsStringSync('''class RoutePaths {
  static const String $featureName = '/$featureName';
}
''');
  logger.success('🧭 Created: lib/routes/route_paths.dart');

  File('${routesDir.path}/route_names.dart').writeAsStringSync('''class RouteNames {
  static const String $featureName = '$featureName';
}
''');
  logger.success('🧭 Created: lib/routes/route_names.dart');

  File('${routesDir.path}/routes.dart').writeAsStringSync('''import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../features/$featureName/${featureName}_exports.dart';
import 'route_names.dart';
import 'route_paths.dart';

part 'routes.g.dart';

@Riverpod(keepAlive: true)
GoRouter appRouter(Ref ref) {
  return GoRouter(
    initialLocation: RoutePaths.$featureName,
    routes: [
      GoRoute(
        path: RoutePaths.$featureName,
        name: RouteNames.$featureName,
        builder: (context, state) => const ${className}View(),
      ),
    ],
  );
}
''');
  logger.success('🧭 Created: lib/routes/routes.dart');

  File('${routesDir.path}/routes_exports.dart').writeAsStringSync('''export 'route_names.dart';
export 'route_paths.dart';
export 'routes.dart';
''');
  logger.success('🧭 Created: lib/routes/routes_exports.dart');
}

// ------------------------------------------------------------------
// 🧩 Feature Providers  (DataSource → Repository → Usecase, keepAlive: true)
// ------------------------------------------------------------------
void _createFeatureProviders(Directory libDir, String featureName, Logger logger) {
  final diDir = Directory('${libDir.path}/features/$featureName');
  if (!diDir.existsSync()) diDir.createSync(recursive: true);

  File('${diDir.path}/${featureName}_providers.dart')
    ..createSync(recursive: true)
    ..writeAsStringSync(
        '''import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../core/providers/network_providers.dart';
import 'data/datasources/signin_remote_datasource/signin_remote_datasource.dart';
import 'data/repositories_impl/signin_repository_impl.dart';
import 'domain/repositories/signin_repository.dart';
import 'domain/usecases/signin_usecase.dart';

part '${featureName}_providers.g.dart';

@Riverpod(keepAlive: true)
ISigninRemoteDatasource signinRemoteDatasource(Ref ref) =>
    SigninRemoteDatasourceImpl(dioHelper: ref.watch(dioHelperProvider));

@Riverpod(keepAlive: true)
ISigninRepository signinRepository(Ref ref) =>
    SigninRepositoryImpl(dataSource: ref.watch(signinRemoteDatasourceProvider));

@Riverpod(keepAlive: true)
SignInUsecase signInUsecase(Ref ref) =>
    SignInUsecase(repository: ref.watch(signinRepositoryProvider));
''');
  logger.success('🧩 Created: lib/features/$featureName/${featureName}_providers.dart');
}
