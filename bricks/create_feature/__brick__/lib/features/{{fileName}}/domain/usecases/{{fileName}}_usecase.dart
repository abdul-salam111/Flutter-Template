import '../../../../core/networks/networks_exports.dart';
import '../../../../core/shared/shared_exports.dart';
import '../../data/models/request_models/{{fileName}}_params.dart';
import '../../data/models/response_models/{{fileName}}_response.dart';
import '../repositories/{{fileName}}_repository.dart';

class {{className}}Usecase implements Usecase<{{className}}Response, {{className}}Params> {
  final I{{className}}Repository repository;

  {{className}}Usecase({required this.repository});

  @override
  Future<Either<AppException, {{className}}Response>> call({{className}}Params params) {
    return repository.performAction(params: params);
  }
}
