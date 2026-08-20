import 'package:flutter/foundation.dart';

import '../../../../../core/routes/routes_exports.dart';
import '../../../../../core/services/services_exports.dart';
import '../../../../../core/shared/shared_exports.dart';
import '../../../data/models/request_models/login_user/login_user.dart';
import '../../../data/models/response_models/user_data_model/user_model.dart';
import '../../../domain/usecases/signin_usecase.dart';

class SigninViewModel extends ChangeNotifier with UseCaseExecutor {
  final SigninUsecase _signinUsecase;

  SigninViewModel({required SigninUsecase signinUsecase})
    : _signinUsecase = signinUsecase;

  UserModel? _userModel;
  UserModel? get userModel => _userModel;

  Future<void> signin(String userId, String password) async {
    await execute(
      call: () => _signinUsecase(LoginUser(email: userId, password: password)),
      onSuccess: (user) async {
        _userModel = user;
        await SessionController.instance.saveUserInStorage(user);
        await SessionController.instance.loadUserFromStorage();
        AppNavigator.goNamed(RouteNames.signin);
      },
    );
  }
}
