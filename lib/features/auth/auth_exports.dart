// Auth feature barrel — exposes only what is needed outside this feature.
// Domain internals (entities, repository interface, usecase) are imported
// directly by the DI module and do not need to be part of the public API.

export 'presentation/signin/blocs/signin_bloc.dart';
export 'presentation/signin/views/signin_view.dart';
export './domain/repositories/auth_repository.dart';





