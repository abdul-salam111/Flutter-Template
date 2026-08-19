import '../../../../core/networks/networks_exports.dart';
import '../../../../core/shared/shared_exports.dart';
import '../datasources/remote_{{fileName}}_datasource.dart';
import '../models/request_models/{{fileName}}_params.dart';
import '../models/response_models/{{fileName}}_response.dart';
import '../../domain/repositories/{{fileName}}_repository.dart';

class {{className}}RepositoryImpl extends BaseRepository implements I{{className}}Repository {
  final IRemote{{className}}DataSource dataSource;

  {{className}}RepositoryImpl({required this.dataSource});

  @override
  Future<Either<AppException, {{className}}Response>> performAction({
    required {{className}}Params params,
  }) {
    return execute(
      call: () => dataSource.performAction(params: params),
    );
  }
}
