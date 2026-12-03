import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:wristern_app/features/auth/repositories/auth_repository.dart';

class LoginState {
  final bool isLoading;
  final String? errorMessage;
  final bool isSuccess;

  const LoginState({
    this.isLoading = false,
    this.errorMessage,
    this.isSuccess = false,
  });
}

class LoginViewModel extends Notifier<LoginState> {
  late AuthRepository _authRepository;

  @override
  LoginState build() {
    _authRepository = AuthRepository();
    return const LoginState();
  }

  void resetState() {
    state = const LoginState();
  }

  Future<void> login({required String email, required String password}) async {
    state = const LoginState(isLoading: true);

    try {
      final response = await _authRepository.signInWithEmail(
        email: email,
        password: password,
      );

      if (response.session != null) {
        state = const LoginState(isSuccess: true);
      } else {
        state = const LoginState(
          errorMessage: 'Unable to sign in. Please try again.',
        );
      }
    } on AuthException catch (error) {
      state = LoginState(errorMessage: error.message);
    } catch (error) {
      state = const LoginState(
        errorMessage: 'Something went wrong. Please try again.',
      );
    }
  }

  Future<void> signInWithGoogle() async {
    state = const LoginState(isLoading: true);

    try {
      final launched = await _authRepository.signInWithGoogle();

      if (!launched) {
        state = const LoginState(
          errorMessage: 'Unable to start Google sign-in.',
        );
        return;
      }

      // Google authentication will continue in the browser.
      state = const LoginState();
    } on AuthException catch (error) {
      state = LoginState(errorMessage: error.message);
    } catch (error) {
      state = const LoginState(
        errorMessage: 'Google sign-in failed. Please try again.',
      );
    }
  }
}

final loginViewModelProvider = NotifierProvider<LoginViewModel, LoginState>(
  LoginViewModel.new,
);
