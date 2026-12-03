import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:wristern_app/features/auth/repositories/auth_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

class OtpState {
  final bool isSending;
  final bool isVerifying;
  final String? errorMessage;
  final bool isOtpSent;
  final bool isVerified;

  const OtpState({
    this.isSending = false,
    this.isVerifying = false,
    this.errorMessage,
    this.isOtpSent = false,
    this.isVerified = false,
  });

  OtpState copyWith({
    bool? isSending,
    bool? isVerifying,
    String? errorMessage,
    bool clearError = false,
    bool? isOtpSent,
    bool? isVerified,
  }) {
    return OtpState(
      isSending: isSending ?? this.isSending,
      isVerifying: isVerifying ?? this.isVerifying,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
      isOtpSent: isOtpSent ?? this.isOtpSent,
      isVerified: isVerified ?? this.isVerified,
    );
  }
}

class OtpViewModel extends Notifier<OtpState> {
  late AuthRepository _authRepository;

  static const String _otpRequestTimeKey = 'wristern_otp_last_requested_at';

  Future<void> _saveOtpRequestTime() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setInt(
      _otpRequestTimeKey,
      DateTime.now().millisecondsSinceEpoch,
    );
  }

  Future<int> getRemainingSeconds() async {
    final prefs = await SharedPreferences.getInstance();

    final lastRequestedAt = prefs.getInt(_otpRequestTimeKey);

    if (lastRequestedAt == null) {
      return 0;
    }

    final lastRequestTime = DateTime.fromMillisecondsSinceEpoch(
      lastRequestedAt,
    );

    final elapsedSeconds = DateTime.now().difference(lastRequestTime).inSeconds;

    final remainingSeconds = 60 - elapsedSeconds;

    return remainingSeconds > 0 ? remainingSeconds : 0;
  }

  @override
  OtpState build() {
    _authRepository = AuthRepository();
    return const OtpState();
  }

  String _getOtpErrorMessage(AuthException error) {
    final message = error.message.toLowerCase();

    if (message.contains('rate limit') ||
        message.contains('too many requests') ||
        message.contains('limit exceeded')) {
      return 'Too many requests. Please wait before trying again.';
    }

    if (message.contains('expired') || message.contains('invalid')) {
      return 'Invalid or expired OTP. Please check the code or request a new one.';
    }

    if (message.contains('invalid') ||
        message.contains('token') ||
        message.contains('otp')) {
      return 'Invalid OTP. Please check the code and try again.';
    }

    return error.message;
  }

  // Send the first OTP.
  Future<void> sendOtp(String email) async {
    state = state.copyWith(
      isSending: true,
      isVerifying: false,
      clearError: true,
    );

    try {
      await _authRepository.sendEmailOtp(email: email);
      await _saveOtpRequestTime();

      state = state.copyWith(
        isSending: false,
        isOtpSent: true,
        clearError: true,
      );
    } on AuthException catch (error) {
      state = state.copyWith(
        isSending: false,
        errorMessage: _getOtpErrorMessage(error),
      );
    } catch (error) {
      state = state.copyWith(
        isSending: false,
        errorMessage: 'Unable to send OTP. Please try again.',
      );
    }
  }

  // Resend OTP without changing the screen.
  Future<void> resendOtp(String email) async {
    state = state.copyWith(isSending: true, clearError: true);

    try {
      await _authRepository.sendEmailOtp(email: email);
      await _saveOtpRequestTime();

      state = state.copyWith(
        isSending: false,
        isOtpSent: true,
        clearError: true,
      );
    } on AuthException catch (error) {
      state = state.copyWith(
        isSending: false,
        errorMessage: _getOtpErrorMessage(error),
      );
    } catch (error) {
      state = state.copyWith(
        isSending: false,
        errorMessage: 'Unable to resend OTP. Please try again.',
      );
    }
  }

  // Verify the six-digit OTP.
  Future<void> verifyOtp({required String email, required String token}) async {
    state = state.copyWith(isVerifying: true, clearError: true);

    try {
      final response = await _authRepository.verifyEmailOtp(
        email: email,
        token: token,
      );

      if (response.session != null) {
        state = state.copyWith(
          isVerifying: false,
          isVerified: true,
          clearError: true,
        );
      } else {
        state = state.copyWith(
          isVerifying: false,
          errorMessage: 'OTP verification failed. Please try again.',
        );
      }
    } on AuthException catch (error) {
      state = state.copyWith(
        isVerifying: false,
        errorMessage: _getOtpErrorMessage(error),
      );
    } catch (error) {
      state = state.copyWith(
        isVerifying: false,
        errorMessage: 'Something went wrong. Please try again.',
      );
    }
  }

  void clearError() {
    state = state.copyWith(clearError: true);
  }

  void resetState() {
    state = const OtpState();
  }
}

final otpViewModelProvider = NotifierProvider<OtpViewModel, OtpState>(
  OtpViewModel.new,
);
