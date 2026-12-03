import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AuthRepository {
  final SupabaseClient _supabase = Supabase.instance.client;

  // Email and password signup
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

  // Email and password login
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

  // Send OTP to an existing user's email
  Future<void> sendEmailOtp({required String email}) async {
    await _supabase.auth.signInWithOtp(email: email, shouldCreateUser: false);
  }

  // Verify the email OTP
  Future<AuthResponse> verifyEmailOtp({
    required String email,
    required String token,
  }) async {
    final response = await _supabase.auth.verifyOTP(
      email: email,
      token: token,
      type: OtpType.email,
    );

    return response;
  }

  // Google login
  Future<bool> signInWithGoogle() async {
    final response = await _supabase.auth.signInWithOAuth(
      OAuthProvider.google,
      redirectTo: kIsWeb ? Uri.base.origin : 'io.wristern.app://login-callback',
    );

    return response;
  }

  // Listen to authentication changes
  Stream<AuthState> get authStateChanges async* {
    yield AuthState(
      AuthChangeEvent.initialSession,
      _supabase.auth.currentSession,
    );

    yield* _supabase.auth.onAuthStateChange;
  }

  // Logout
  Future<void> signOut() async {
    await _supabase.auth.signOut();
  }
}
