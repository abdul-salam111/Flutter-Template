import '../../../../core/networks/networks_exports.dart';
import '../../../../core/shared/shared_exports.dart';
import '../../data/models/request_models/{{fileName}}_params.dart';
import '../../data/models/response_models/{{fileName}}_response.dart';

abstract interface class I{{className}}Repository {
  Future<Either<AppException, {{className}}Response>> performAction({
    required {{className}}Params params,
  });
}
