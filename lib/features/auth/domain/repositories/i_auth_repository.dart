import 'package:fpdart/fpdart.dart';

import '../../../../core/shared/shared_exports.dart';
import '../../auth_exports.dart';

abstract interface class IAuthRepository {
  Future<Either<Failure, UserSession>> signinUserById({
    required LoginUserById loginUserById,
  });
}
