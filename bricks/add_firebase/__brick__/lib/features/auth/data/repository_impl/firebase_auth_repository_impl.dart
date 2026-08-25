// FILE: lib/features/auth/data/repository_impl/firebase_auth_repository_impl.dart

import 'package:fpdart/fpdart.dart';

import '../../../../core/networks/firebase/firebase_auth_helper.dart';
import '../../../../core/shared/shared_exports.dart';
import '../../auth_exports.dart';

/// Firebase-Auth-backed alternative to `AuthRepositoryImpl` — implements
/// the exact same `IAuthRepository` contract that one does, so nothing
/// above the repository boundary (the usecase, viewmodel, view,
/// SessionController) needs to change to use it: `UserSession` already
/// has no REST-specific shape (just `accessToken`/`refreshToken`/
/// `tokenType`), and `LoginUserById` already only carries `uid`/
/// `password` — this maps `uid` to the email Firebase's email/password
/// sign-in expects. If this project's `uid` isn't actually an email
/// address, adjust the call below accordingly.
///
/// NOT registered in app_dependencies.dart by default — the REST-backed
/// `AuthRepositoryImpl` stays the active `IAuthRepository` implementation
/// so running this brick doesn't silently change your app's auth
/// backend. See this brick's own console output (and
/// `signin_binding.dart`) for the one-line DI swap that switches auth
/// over to Firebase.
class FirebaseAuthRepositoryImpl extends BaseRepository
    implements IAuthRepository {
  final FirebaseAuthHelper firebaseAuthHelper;

  FirebaseAuthRepositoryImpl({required this.firebaseAuthHelper});

  @override
  Future<Either<Failure, UserSession>> signinUserById({
    required LoginUserById loginUserById,
  }) {
    return execute(
      call: () async {
        final user = await firebaseAuthHelper.signInWithEmail(
          email: loginUserById.uid ?? '',
          password: loginUserById.password ?? '',
        );
        final accessToken = await user.getIdToken();
        return UserSession(
          accessToken: accessToken ?? '',
          refreshToken: user.refreshToken,
          tokenType: 'Bearer',
        );
      },
    );
  }
}
