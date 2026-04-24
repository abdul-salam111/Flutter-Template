import '../../../../../app_exports.dart';

class SignupState extends Equatable {
  final dynamic data;
  final String? message;
  final ApiStatus apiStatus;

  const SignupState({
    this.data,
    this.message,
    this.apiStatus = ApiStatus.initial,
  });

  SignupState copyWith({
    dynamic data,
    String? message,
    ApiStatus? apiStatus,
  }) {
    return SignupState(
      data: data ?? this.data,
      message: message ?? this.message,
      apiStatus: apiStatus ?? this.apiStatus,
    );
  }

  @override
  List<Object?> get props => [data, message, apiStatus];
}
