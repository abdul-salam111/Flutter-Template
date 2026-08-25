import 'dart:io';
import 'package:mason/mason.dart';

Future<void> run(HookContext context) async {
  final logger = context.logger;
  final confirm = context.vars['confirm'] as bool? ?? false;

  final libDir = Directory('${Directory.current.path}/lib');
  final firebaseDir = Directory('${libDir.path}/core/networks/firebase');

  if (!firebaseDir.existsSync()) {
    logger.err(
      '❌ ${firebaseDir.path} doesn\'t exist — add_firebase doesn\'t look '
      'like it has been run on this project. Nothing to remove.',
    );
    exit(1);
  }

  // Hard stop (not just a warning) if IAuthRepository is currently wired
  // to FirebaseAuthRepositoryImpl — deleting that class out from under an
  // active registration would leave signin_binding.dart referencing an
  // undefined type, breaking the build. add_firebase never wires this up
  // itself, but the developer may have made the one-line swap it
  // documents.
  final bindingFile = File(
    '${libDir.path}/features/auth/presentation/signin/dependencies/signin_binding.dart',
  );
  if (bindingFile.existsSync()) {
    // Strip `///` doc-comment lines before checking — add_firebase's own
    // generated comment quotes this exact registration line as an
    // example, which would otherwise false-positive this check even when
    // Firebase was never actually wired up as active.
    final codeOnly = bindingFile
        .readAsStringSync()
        .split(RegExp(r'\r?\n'))
        .where((line) => !line.trim().startsWith('///'))
        .join('\n');
    if (codeOnly.contains(
      'FirebaseAuthRepositoryImpl(firebaseAuthHelper: Get.find())',
    )) {
      logger.err(
        '❌ IAuthRepository is currently registered as '
        'FirebaseAuthRepositoryImpl in signin_binding.dart — removing '
        'Firebase now would break the build. Switch it back to:\n'
        '     AuthRepositoryImpl(dataSource: Get.find())\n'
        'first, then re-run this brick.',
      );
      exit(1);
    }
  }

  if (!confirm) {
    logger.err(
      '❌ Not deleting anything — pass --confirm to actually remove '
      'Firebase Auth. This will delete:\n'
      '   lib/core/networks/firebase/\n'
      '   lib/core/networks/exceptions/firebase_auth_exceptions.dart\n'
      '   lib/features/auth/data/repository_impl/firebase_auth_repository_impl.dart\n'
      'and revert the pubspec.yaml/Gradle/main.dart/'
      'app_dependencies.dart wiring add_firebase added.',
    );
    exit(1);
  }
}
