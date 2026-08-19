import '../../../../core/networks/networks_exports.dart';
import '../../../../core/shared/shared_exports.dart';
import '../datasources/remote_signin_datasource.dart';
import '../models/request_models/login_user/login_user.dart';
import '../models/response_models/user_data_model/user_model.dart';
import '../../domain/repositories/signin_repository.dart';

class SigninRepositoryImpl extends BaseRepository implements ISigninRepository {
  final IRemoteSigninDataSource dataSource;

  SigninRepositoryImpl({required this.dataSource});

  @override
  Future<Either<AppException, UserModel>> signinUser({
    required LoginUser loginUser,
  }) {
    return execute(call: () => dataSource.loginUser(loginUser: loginUser));
  }
}
