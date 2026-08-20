import '../../../../core/constants/constants_exports.dart';
import '../../../../core/shared/shared_exports.dart';
import '../models/request_models/login_user/login_user.dart';
import '../models/response_models/user_data_model/user_model.dart';

abstract interface class IRemoteSigninDataSource {
  Future<UserModel> loginUser({required LoginUser loginUser});
}

class RemoteSigninDataSourceImpl extends BaseRemoteDatasource
    implements IRemoteSigninDataSource {
  RemoteSigninDataSourceImpl({required super.dioHelper});

  @override
  Future<UserModel> loginUser({required LoginUser loginUser}) async {
    return post(
      url: ApiEndPoints.loginByUid,
      parser: (json) => UserModel.fromJson(json),
      body: loginUser.toJson(),
    );
  }
}
