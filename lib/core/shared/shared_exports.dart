// Barrel export for lib/core/shared — the Clean Architecture base classes
// every feature's data/domain layer builds on (BaseRemoteDatasource,
// BaseRepository, Usecase, UseCaseExecutor), plus fpdart's Either (`hide
// State` avoids colliding with Flutter's own `State` class).
export 'package:fpdart/fpdart.dart' hide State;

export 'datasource/base_datasource.dart';
export 'domain/repository/base_repository.dart';
export 'domain/usecase/base_usecase.dart';
export 'domain/usecase/execute_usecase.dart';
