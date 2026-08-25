import 'dart:io';
import 'package:mason/mason.dart';

Future<void> run(HookContext context) async {
  final logger = context.logger;
  final confirm = context.vars['confirm'] as bool? ?? false;

  final projectRoot = Directory.current.path;
  final libDir = Directory('$projectRoot/lib');
  final authDir = Directory('${libDir.path}/features/auth');

  if (!authDir.existsSync() ||
      !File('${authDir.path}/domain/repositories/i_auth_repository.dart')
          .existsSync()) {
    logger.err(
      '❌ lib/features/auth (with domain/repositories/i_auth_repository.dart) '
      'not found — this brick adds a Firebase-backed alternative to the '
      'existing REST auth feature, so that feature needs to exist first.',
    );
    exit(1);
  }

  final firebaseImplFile = File(
    '${authDir.path}/data/repository_impl/firebase_auth_repository_impl.dart',
  );
  if (firebaseImplFile.existsSync()) {
    logger.err(
      '❌ ${firebaseImplFile.path} already exists — add_firebase has '
      'already been run on this project.',
    );
    exit(1);
  }

  if (!File('${libDir.path}/core/app_dependencies.dart').existsSync() ||
      !File('${libDir.path}/main.dart').existsSync() ||
      !File('$projectRoot/pubspec.yaml').existsSync()) {
    logger.err(
      '❌ Could not find lib/core/app_dependencies.dart, lib/main.dart, or '
      'pubspec.yaml — this doesn\'t look like a project scaffolded from '
      'this template.',
    );
    exit(1);
  }

  final mainContent = File('${libDir.path}/main.dart').readAsStringSync();
  if (!mainContent.contains('await AppBindings().dependencies();')) {
    logger.err(
      '❌ lib/main.dart doesn\'t contain the expected '
      '"await AppBindings().dependencies();" line — this brick inserts '
      '"await Firebase.initializeApp();" right before it, and can\'t do '
      'that safely if main.dart has been restructured.',
    );
    exit(1);
  }

  final appDepsContent = File(
    '${libDir.path}/core/app_dependencies.dart',
  ).readAsStringSync();
  if (!appDepsContent.contains(
    'Get.lazyPut(() => FilePickerController(), fenix: true);',
  )) {
    logger.err(
      '❌ lib/core/app_dependencies.dart doesn\'t contain the expected '
      'FilePickerController registration line — this brick inserts the '
      'Firebase registrations right after it, and can\'t do that safely '
      'if app_dependencies.dart has been restructured.',
    );
    exit(1);
  }

  if (!confirm) {
    logger.err(
      '❌ Not making any changes — pass --confirm to actually add '
      'Firebase Auth infrastructure. This will add firebase_core/'
      'firebase_auth to pubspec.yaml, wire Android/iOS Gradle config, and '
      'register FirebaseAuth/FirebaseAuthHelper in app_dependencies.dart.',
    );
    exit(1);
  }
}
