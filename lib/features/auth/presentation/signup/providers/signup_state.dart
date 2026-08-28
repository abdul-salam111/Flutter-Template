import 'package:equatable/equatable.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../domain/entities/auth_entity.dart';

/// Form fields plus the current submission attempt (if any). Riverpod's
/// `AsyncValue` already models loading/data/error for the submission, so
/// there's no separate `ApiStatus` enum like the Bloc sibling's `SignupState`.
class SignupFormState extends Equatable {
  final String name;
  final String email;
  final String password;
  final String confirmPassword;
  final AsyncValue<SigninEntity>? submission;

  const SignupFormState({
    this.name = '',
    this.email = '',
    this.password = '',
    this.confirmPassword = '',
    this.submission,
  });

  SignupFormState copyWith({
    String? name,
    String? email,
    String? password,
    String? confirmPassword,
    AsyncValue<SigninEntity>? submission,
  }) {
    return SignupFormState(
      name: name ?? this.name,
      email: email ?? this.email,
      password: password ?? this.password,
      confirmPassword: confirmPassword ?? this.confirmPassword,
      submission: submission ?? this.submission,
    );
  }

  @override
  List<Object?> get props => [name, email, password, confirmPassword, submission];
}
