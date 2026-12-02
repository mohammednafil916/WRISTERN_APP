import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wristern_app/core/errors/error_handler.dart';
import 'package:wristern_app/core/widgets/app_error.dart';
import 'package:wristern_app/features/auth/viewmodels/auth_viewmodel.dart';
import 'package:wristern_app/features/auth/views/signup_screen.dart';
import 'package:wristern_app/app/startup/splash_screen.dart';

class AuthGate extends ConsumerWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authViewModelProvider);

    return authState.when(
      loading: () => const SplashScreen(),

      error: (error, stackTrace) => AppError(
        message: ErrorHandler.getMessage(error),
        onRetry: () {
          ref.invalidate(authViewModelProvider);
        },
      ),

      data: (state) {
        final session = state.session;

        if (session != null) {
          return Scaffold(
            backgroundColor: Colors.black,
            body: Center(
              child: Text(
                'You are logged in!\n${session.user.email}',
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white),
              ),
            ),
          );
        }

        return const SignupScreen();
      },
    );
  }
}
