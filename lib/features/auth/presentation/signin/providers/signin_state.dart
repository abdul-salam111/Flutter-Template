import 'package:equatable/equatable.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../domain/entities/auth_entity.dart';

/// Form fields plus the current submission attempt (if any). Riverpod's
/// `AsyncValue` already models loading/data/error for the submission, so
/// there's no separate `ApiStatus` enum like the Bloc sibling's `SignInState`.
class SignInFormState extends Equatable {
  final String email;
  final String password;
  final AsyncValue<SigninEntity>? submission;

  const SignInFormState({this.email = '', this.password = '', this.submission});

  SignInFormState copyWith({
    String? email,
    String? password,
    AsyncValue<SigninEntity>? submission,
  }) {
    return SignInFormState(
      email: email ?? this.email,
      password: password ?? this.password,
      submission: submission ?? this.submission,
    );
  }

  @override
  List<Object?> get props => [email, password, submission];
}
