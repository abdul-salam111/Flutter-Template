// Shared barrel — core third-party packages and base classes used across all layers.
export 'package:equatable/equatable.dart';
export 'package:flutter_riverpod/flutter_riverpod.dart';
export 'package:fpdart/fpdart.dart' hide State;

export 'datasource/base_datasource.dart';
export 'domain/failures/failure.dart';
export 'domain/repository/base_repository.dart';
export 'domain/usecases/pagination_params.dart';
export 'domain/usecases/usecase.dart';
export 'presentation/pagination/pagination_notifier.dart';
export 'presentation/pagination/pagination_state.dart';
export 'presentation/usecase/execute_usecase.dart';
