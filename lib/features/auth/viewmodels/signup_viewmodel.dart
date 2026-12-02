import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wristern_app/features/auth/repositories/auth_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SignupState {
  final bool isLoading;
  final String? errorMessage;
  final bool isSuccess;
  final String? successMessage;

  const SignupState({
    this.isLoading = false,
    this.errorMessage,
    this.isSuccess = false,
    this.successMessage,
  });

  SignupState copyWith({
    bool? isLoading,
    String? errorMessage,
    bool? isSuccess,
  }) {
    return SignupState(
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
      isSuccess: isSuccess ?? this.isSuccess,
    );
  }
}

class SignupViewModel extends Notifier<SignupState> {
  late AuthRepository _authRepository;

  @override
  SignupState build() {
    _authRepository = AuthRepository();
    return const SignupState();
  }

  Future<void> signup({
    required String fullName,
    required String email,
    required String password,
  }) async {
    state = const SignupState(isLoading: true);

    try {
      final response = await _authRepository.signUpWithEmail(
        fullName: fullName,
        email: email,
        password: password,
      );

      if (response.user != null) {
        state = SignupState(
          isSuccess: true,
          successMessage: response.session == null
              ? 'Account created! Please check your email to verify your account.'
              : 'Account created successfully!',
        );
      } else {
        state = const SignupState(
          errorMessage: 'Unable to create your account. Please try again.',
        );
      }
    } on AuthException catch (error) {
      state = SignupState(errorMessage: error.message);
    } catch (error) {
      state = const SignupState(
        errorMessage: 'Something went wrong. Please try again.',
      );
    }
  }
}

final signupViewModelProvider = NotifierProvider<SignupViewModel, SignupState>(
  SignupViewModel.new,
);
