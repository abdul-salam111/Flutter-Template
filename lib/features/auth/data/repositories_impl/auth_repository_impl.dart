import '../../../../../app_exports.dart';

class AuthRepositoryImpl extends BaseRepository implements IAuthRepository {
  final IAuthRemoteDatasource dataSource;

  AuthRepositoryImpl({required this.dataSource});

  @override
  Future<Either<Failure, SigninEntity>> signInById({
    required LoginUserById loginUserById,
  }) {
    return execute(
      call: () async {
        final userToken = await dataSource.loginUserById(
          loginUserById: loginUserById,
        );
        return SigninEntity(
          accessToken: userToken.accessToken ?? '',
          refreshToken: userToken.refreshToken,
          tokenType: userToken.tokenType,
        );
      },
    );
  }
}
