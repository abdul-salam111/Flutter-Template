import 'package:fpdart/fpdart.dart' hide State;

import '../../../networks/networks_exports.dart';

abstract interface class Usecase<SuccessType, Params> {
  Future<Either<AppException, SuccessType>> call(Params params);
}

class NoParams {}
