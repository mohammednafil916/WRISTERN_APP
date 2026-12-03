import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AuthRepository {
  final SupabaseClient _supabase = Supabase.instance.client;

  Future<AuthResponse> signUpWithEmail({
    required String fullName,
    required String email,
    required String password,
  }) async {
    final response = await _supabase.auth.signUp(
      email: email,
      password: password,
      data: {'full_name': fullName},
    );

    return response;
  }

  Future<AuthResponse> signInWithEmail({
    required String email,
    required String password,
  }) async {
    final response = await _supabase.auth.signInWithPassword(
      email: email,
      password: password,
    );

    return response;
  }

  Future<bool> signInWithGoogle() async {
    final response = await _supabase.auth.signInWithOAuth(
      OAuthProvider.google,
      redirectTo: kIsWeb ? Uri.base.origin : 'io.wristern.app://login-callback',
    );

    return response;
  }

  Stream<AuthState> get authStateChanges async* {
    // Send the current authentication session first.
    yield AuthState(
      AuthChangeEvent.initialSession,
      _supabase.auth.currentSession,
    );

    // Listen for future authentication changes.
    yield* _supabase.auth.onAuthStateChange;
  }

  Future<void> signOut() async {
    await _supabase.auth.signOut();
  }
}
