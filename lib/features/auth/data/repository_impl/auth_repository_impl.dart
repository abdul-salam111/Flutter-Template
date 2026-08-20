import '../../../../core/shared/shared_exports.dart';
import '../datasources/remote_auth_datasource.dart';
import '../models/request_models/login_user/login_user.dart';
import '../models/response_models/user_data_model/user_model.dart';
import '../../domain/repositories/auth_repository.dart';

class AuthRepositoryImpl extends BaseRepository implements IAuthRepository {
  final IRemoteAuthDataSource dataSource;

  AuthRepositoryImpl({required this.dataSource});

  @override
  Future<Result<UserModel>> signinUser({required LoginUser loginUser}) {
    return execute(call: () => dataSource.loginUser(loginUser: loginUser));
  }
}
