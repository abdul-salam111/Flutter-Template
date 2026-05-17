// Shared barrel — re-exports the core third-party packages used throughout
// every architectural layer (equatable, flutter_bloc, fpdart) plus the
// shared base classes. Import this one file from data/domain layer files
// instead of importing each package individually.
export 'package:equatable/equatable.dart';
export 'package:flutter_bloc/flutter_bloc.dart';
export 'package:fpdart/fpdart.dart' hide State;

export 'datasource/base_datasource.dart';
export 'domain/failures/failure.dart';
export 'domain/repository/base_repository.dart';
export 'domain/usecases/usecase.dart';
export 'presentation/bloc_observer/app_bloc_observer.dart';
export 'presentation/mixins/usecase_executer_mixin.dart';
