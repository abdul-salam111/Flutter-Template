import '../../auth_exports.dart';

class AuthRepositoryImpl extends BaseRepository implements IAuthRepository {
  final IRemoteAuthDataSource dataSource;

  AuthRepositoryImpl({required this.dataSource});

  @override
  Future<Either<AppException, UserSession>> signinUserById({
    required LoginUserById loginUserById,
  }) {
    return execute(
      call: () async {
        final dto = await dataSource.loginUserById(loginUserById: loginUserById);
        return UserSession(
          accessToken: dto.accessToken ?? '',
          refreshToken: dto.refreshToken,
          tokenType: dto.tokenType,
        );
      },
    );
  }
}
