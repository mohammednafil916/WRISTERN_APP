import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wristern_app/core/constants/app_colors.dart';
import 'package:wristern_app/core/constants/app_constants.dart';
import 'package:wristern_app/core/widgets/app_text_field.dart';
import 'package:wristern_app/features/auth/viewmodels/login_viewmodel.dart';
import 'package:wristern_app/features/auth/viewmodels/otp_viewmodel.dart';
import 'package:go_router/go_router.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();

  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      ref.read(loginViewModelProvider.notifier).resetState();
      ref.read(otpViewModelProvider.notifier).resetState();
    });
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // Email and password login
  void _login() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    ref
        .read(loginViewModelProvider.notifier)
        .login(
          email: _emailController.text.trim(),
          password: _passwordController.text,
        );
  }

  // Send email OTP
  Future<void> _sendOtp() async {
    final email = _emailController.text.trim();

    final emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

    if (!emailRegex.hasMatch(email)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a valid email address first.'),
        ),
      );
      return;
    }

    await ref.read(otpViewModelProvider.notifier).sendOtp(email);
  }

  @override
  Widget build(BuildContext context) {
    final loginState = ref.watch(loginViewModelProvider);
    final otpState = ref.watch(otpViewModelProvider);

    // Navigate to OTP verification after Supabase sends the code.
    ref.listen<OtpState>(otpViewModelProvider, (previous, next) {
      if (next.isOtpSent && previous?.isOtpSent != true) {
        context.push('/verify-otp', extra: _emailController.text.trim());
      }
    });

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Icon(Icons.watch, color: AppColors.primary, size: 55),

                  const SizedBox(height: 12),

                  Text(
                    AppConstants.appName,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.displayLarge
                        ?.copyWith(color: AppColors.primary),
                  ),

                  const SizedBox(height: 6),

                  Text(
                    AppConstants.tagline,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium
                        ?.copyWith(color: AppColors.textSecondary),
                  ),

                  const SizedBox(height: 36),

                  Text(
                    'Welcome Back',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),

                  const SizedBox(height: 28),

                  // Email Address
                  AppTextField(
                    controller: _emailController,
                    label: 'Email Address',
                    hint: 'Enter your email',
                    prefixIcon: Icons.email_outlined,
                    keyboardType: TextInputType.emailAddress,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Please enter your email';
                      }

                      final emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

                      if (!emailRegex.hasMatch(value.trim())) {
                        return 'Please enter a valid email';
                      }

                      return null;
                    },
                  ),

                  const SizedBox(height: 18),

                  // Password
                  AppTextField(
                    controller: _passwordController,
                    label: 'Password',
                    hint: 'Enter your password',
                    prefixIcon: Icons.lock_outline,
                    isPassword: true,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter your password';
                      }

                      return null;
                    },
                  ),

                  const SizedBox(height: 18),

                  // Login Error
                  if (loginState.errorMessage != null) ...[
                    Text(
                      loginState.errorMessage!,
                      style: const TextStyle(color: AppColors.error),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                  ],

                  // Login Success
                  if (loginState.isSuccess) ...[
                    const Text(
                      'Login successful!',
                      style: TextStyle(color: AppColors.success),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                  ],

                  // Email and Password Login
                  ElevatedButton(
                    onPressed: loginState.isLoading ? null : _login,
                    child: loginState.isLoading
                        ? const SizedBox(
                            height: 22,
                            width: 22,
                            child: CircularProgressIndicator(
                              color: AppColors.background,
                              strokeWidth: 2,
                            ),
                          )
                        : const Text('Sign In'),
                  ),

                  const SizedBox(height: 16),

                  // Email OTP Login
                  OutlinedButton(
                    onPressed: otpState.isSending ? null : _sendOtp,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.primary,
                      side: const BorderSide(color: AppColors.primary),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    child: otpState.isSending
                        ? const SizedBox(
                            height: 22,
                            width: 22,
                            child: CircularProgressIndicator(
                              color: AppColors.primary,
                              strokeWidth: 2,
                            ),
                          )
                        : const Text('Sign In with Email OTP'),
                  ),

                  // OTP Error
                  if (otpState.errorMessage != null) ...[
                    const SizedBox(height: 10),
                    Text(
                      otpState.errorMessage!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: AppColors.error),
                    ),
                  ],

                  const SizedBox(height: 16),

                  // Google Login
                  OutlinedButton(
                    onPressed: loginState.isLoading
                        ? null
                        : () {
                            ref
                                .read(loginViewModelProvider.notifier)
                                .signInWithGoogle();
                          },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.textPrimary,
                      side: const BorderSide(color: AppColors.primary),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Image.asset(
                          'assets/images/google.png',
                          height: 22,
                          width: 22,
                        ),
                        const SizedBox(width: 12),
                        const Text('Continue with Google'),
                      ],
                    ),
                  ),

                  const SizedBox(height: 18),

                  // Signup Navigation
                  TextButton(
                    onPressed: () {
                      context.push('/signup');
                    },
                    child: const Text("Don't have an account? Create Account"),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
