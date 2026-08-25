import 'package:equatable/equatable.dart';
import '../../../../../core/constants/app_enums.dart';
import '../../../domain/entities/auth_entity.dart';

class SignupState extends Equatable {
  final SigninEntity? signupEntity;
  final String? message;
  final ApiStatus apiStatus;
  final String name;
  final String email;
  final String password;
  final String confirmPassword;

  const SignupState({
    this.signupEntity,
    this.message,
    this.apiStatus = ApiStatus.INITIAL,
    this.name = '',
    this.email = '',
    this.password = '',
    this.confirmPassword = '',
  });

  SignupState copyWith({
    SigninEntity? signupEntity,
    String? message,
    ApiStatus? apiStatus,
    String? name,
    String? email,
    String? password,
    String? confirmPassword,
  }) {
    return SignupState(
      signupEntity: signupEntity ?? this.signupEntity,
      message: message ?? this.message,
      apiStatus: apiStatus ?? this.apiStatus,
      name: name ?? this.name,
      email: email ?? this.email,
      password: password ?? this.password,
      confirmPassword: confirmPassword ?? this.confirmPassword,
    );
  }

  @override
  List<Object?> get props => [
        signupEntity,
        message,
        apiStatus,
        name,
        email,
        password,
        confirmPassword,
      ];
}
