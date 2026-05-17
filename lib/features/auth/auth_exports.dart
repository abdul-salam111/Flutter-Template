// Auth feature barrel — exports the public API of the auth feature.
// Import this from outside the feature instead of individual file paths.
// Data layer internals (DTOs, datasources, repository impls) are intentionally
// excluded — they are implementation details consumed only by DI modules.

// Domain layer
export 'domain/entities/auth_entity.dart';
export 'domain/entities/signin_params.dart';
export 'domain/repositories/auth_repository.dart';
export 'domain/usecases/signin_usecase.dart';

// Presentation layer
export 'presentation/signin/blocs/signin_bloc.dart';
export 'presentation/signin/blocs/signin_event.dart';
export 'presentation/signin/blocs/signin_state.dart';
export 'presentation/signin/views/signin_view.dart';
