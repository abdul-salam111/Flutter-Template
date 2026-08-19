import '../../../../core/shared/shared_exports.dart';
import '../../data/models/request_models/login_user/login_user.dart';
import '../../data/models/response_models/user_data_model/user_model.dart';

abstract interface class ISigninRepository {
  Future<Result<UserModel>> signinUser({required LoginUser loginUser});
}
