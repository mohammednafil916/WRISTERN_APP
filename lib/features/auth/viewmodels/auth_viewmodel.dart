import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:wristern_app/features/auth/repositories/auth_repository.dart';

class AuthViewModel extends StreamNotifier<AuthState> {
  late AuthRepository _authRepository;

  @override
  Stream<AuthState> build() {
    _authRepository = AuthRepository();

    return _authRepository.authStateChanges;
  }

  Future<void> signOut() async {
    await _authRepository.signOut();
  }
}

final authViewModelProvider = StreamNotifierProvider<AuthViewModel, AuthState>(
  AuthViewModel.new,
);
