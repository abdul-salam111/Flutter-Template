import '../../../../../core/shared/shared_exports.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/entities/auth_entity.dart';
import '../datasources/auth_remote_datasource/auth_remote_datasource.dart';
import '../models/request_models/login_user_by_id/login_user_by_id.dart';

class AuthRepositoryImpl extends BaseRepository implements AuthRepository {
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
