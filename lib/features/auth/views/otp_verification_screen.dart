import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wristern_app/core/constants/app_colors.dart';
import 'package:wristern_app/features/auth/viewmodels/otp_viewmodel.dart';

class OtpVerificationScreen extends ConsumerStatefulWidget {
  final String email;

  const OtpVerificationScreen({super.key, required this.email});

  @override
  ConsumerState<OtpVerificationScreen> createState() =>
      _OtpVerificationScreenState();
}

class _OtpVerificationScreenState extends ConsumerState<OtpVerificationScreen> {
  final List<TextEditingController> _controllers = List.generate(
    6,
    (_) => TextEditingController(),
  );

  final List<FocusNode> _focusNodes = List.generate(6, (_) => FocusNode());

  Timer? _countdownTimer;

  int _remainingSeconds = 60;

  String get _otp => _controllers.map((controller) => controller.text).join();

  void _handleOtpChange(int index, String value) {
    // Keep only numeric digits.
    final digits = value.replaceAll(RegExp(r'[^0-9]'), '');

    // Handle pasting multiple digits.
    if (digits.length > 1) {
      for (int i = index; i < 6; i++) {
        final digitIndex = i - index;

        _controllers[i].text = digitIndex < digits.length
            ? digits[digitIndex]
            : '';
      }

      // Focus the next empty box, or unfocus when all six are filled.
      final nextIndex = index + digits.length;

      if (nextIndex < 6) {
        _focusNodes[nextIndex].requestFocus();
      } else {
        _focusNodes[5].unfocus();
      }
    } else {
      // Handle normal single-digit entry.
      if (digits.isEmpty) {
        _controllers[index].clear();

        if (index > 0) {
          _focusNodes[index - 1].requestFocus();
        }
      } else {
        _controllers[index].text = digits;

        if (index < 5) {
          _focusNodes[index + 1].requestFocus();
        } else {
          _focusNodes[index].unfocus();
        }
      }
    }

    ref.read(otpViewModelProvider.notifier).clearError();
    setState(() {});
  }

  @override
  void initState() {
    super.initState();
    _initializeCountdown();
  }

  Future<void> _initializeCountdown() async {
    final remainingSeconds = await ref
        .read(otpViewModelProvider.notifier)
        .getRemainingSeconds();

    if (!mounted) return;

    setState(() {
      _remainingSeconds = remainingSeconds;
    });

    if (_remainingSeconds > 0) {
      _startCountdown();
    }
  }

  // Start the 60-second countdown
  void _startCountdown() {
    _countdownTimer?.cancel();

    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }

      if (_remainingSeconds > 0) {
        setState(() {
          _remainingSeconds--;
        });
      } else {
        timer.cancel();
      }
    });
  }

  // Verify OTP
  Future<void> _verifyOtp() async {
    if (_otp.length != 6) return;

    await ref
        .read(otpViewModelProvider.notifier)
        .verifyOtp(email: widget.email, token: _otp);
  }

  // Resend OTP
  Future<void> _resendOtp() async {
    await ref.read(otpViewModelProvider.notifier).resendOtp(widget.email);

    if (!mounted) return;

    final otpState = ref.read(otpViewModelProvider);

    if (otpState.isOtpSent && otpState.errorMessage == null) {
      for (final controller in _controllers) {
        controller.clear();
      }

      _focusNodes.first.requestFocus();

      setState(() {});

      _remainingSeconds = await ref
          .read(otpViewModelProvider.notifier)
          .getRemainingSeconds();

      if (!mounted) return;

      if (_remainingSeconds > 0) {
        _startCountdown();
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('A new OTP has been sent to your email.')),
      );
    }
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();

    for (final controller in _controllers) {
      controller.dispose();
    }

    for (final node in _focusNodes) {
      node.dispose();
    }

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final otpState = ref.watch(otpViewModelProvider);

    final minutes = (_remainingSeconds ~/ 60).toString().padLeft(2, '0');

    final seconds = (_remainingSeconds % 60).toString().padLeft(2, '0');

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        title: const Text('Verify Email'),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.mark_email_read_outlined,
                  size: 64,
                  color: AppColors.primary,
                ),

                const SizedBox(height: 24),

                Text(
                  'Enter Verification Code',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),

                const SizedBox(height: 12),

                Text(
                  'Enter the 6-digit code sent to\n${widget.email}',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium
                      ?.copyWith(color: AppColors.textSecondary),
                ),

                const SizedBox(height: 36),

                // Six OTP input boxes
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: List.generate(6, (index) {
                    return SizedBox(
                      width: 52,
                      child: Focus(
                        onKeyEvent: (node, event) {
                          if (event is KeyDownEvent &&
                              event.logicalKey ==
                                  LogicalKeyboardKey.backspace &&
                              _controllers[index].text.isEmpty &&
                              index > 0) {
                            _focusNodes[index - 1].requestFocus();
                            return KeyEventResult.handled;
                          }

                          return KeyEventResult.ignored;
                        },
                        child: TextField(
                          controller: _controllers[index],
                          focusNode: _focusNodes[index],
                          keyboardType: TextInputType.number,
                          textAlign: TextAlign.center,
                          maxLength: 6,
                          enabled: !otpState.isVerifying,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                          ],
                          style: const TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                            letterSpacing: 1.5,
                          ),
                          decoration: InputDecoration(
                            counterText: '',
                            filled: true,
                            fillColor: const Color(0xFF292929),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(
                                color: AppColors.textSecondary,
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(
                                color: AppColors.primary,
                                width: 2,
                              ),
                            ),
                          ),
                          onChanged: (value) {
                            _handleOtpChange(index, value);
                          },
                        ),
                      ),
                    );
                  }),
                ),

                const SizedBox(height: 24),

                // Error message
                if (otpState.errorMessage != null)
                  Text(
                    otpState.errorMessage!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: AppColors.error),
                  ),

                const SizedBox(height: 16),

                // Verify button
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: otpState.isVerifying || _otp.length != 6
                        ? null
                        : _verifyOtp,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.black,
                    ),
                    child: otpState.isVerifying
                        ? const CircularProgressIndicator(color: Colors.black)
                        : const Text('Verify OTP'),
                  ),
                ),

                const SizedBox(height: 24),

                // Resend countdown
                if (_remainingSeconds > 0) ...[
                  Text(
                    'Resend OTP in $minutes:$seconds',
                    style: const TextStyle(color: AppColors.textSecondary),
                  ),
                ] else ...[
                  TextButton(
                    onPressed: otpState.isSending || otpState.isVerifying
                        ? null
                        : _resendOtp,
                    child: const Text(
                      'Resend OTP',
                      style: TextStyle(color: AppColors.primary),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
