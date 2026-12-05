import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wristern_app/features/auth/viewmodels/auth_viewmodel.dart';
import 'package:wristern_app/features/auth/views/login_screen.dart';
import 'package:wristern_app/features/auth/views/signup_screen.dart';
import 'package:wristern_app/features/user/home/views/user_home_screen.dart';
import 'package:wristern_app/app/startup/splash_screen.dart';
import 'package:wristern_app/core/errors/error_handler.dart';
import 'package:wristern_app/core/widgets/app_error.dart';
import 'package:wristern_app/features/auth/views/otp_verification_screen.dart';
import 'package:wristern_app/features/user/profile/views/profile_screen.dart';
import 'package:wristern_app/features/user/profile/models/profile_model.dart';
import 'package:wristern_app/features/user/profile/views/edit_profile_screen.dart';
import 'package:wristern_app/features/user/catalog/views/catalog_screen.dart';

class AuthRefreshNotifier extends ChangeNotifier {
  void refresh() {
    notifyListeners();
  }
}

final appRouterProvider = Provider<GoRouter>((ref) {
  final authRefreshNotifier = AuthRefreshNotifier();

  // Refresh GoRouter whenever authentication state changes.
  ref.listen(authViewModelProvider, (previous, next) {
    authRefreshNotifier.refresh();
  });

  final router = GoRouter(
    initialLocation: '/loading',
    refreshListenable: authRefreshNotifier,

    redirect: (context, state) {
      final authState = ref.read(authViewModelProvider);
      final currentLocation = state.matchedLocation;

      // Handle authentication errors.
      if (authState.hasError) {
        return currentLocation == '/auth-error' ? null : '/auth-error';
      }

      // Wait for authentication initialization.
      if (authState.isLoading) {
        return currentLocation == '/loading' ? null : '/loading';
      }

      final session = authState.value?.session;
      final isLoggedIn = session != null;

      final isAuthRoute =
          currentLocation == '/login' ||
          currentLocation == '/signup' ||
          currentLocation == '/verify-otp';

      // Redirect logged-out users.
      if (!isLoggedIn && !isAuthRoute) {
        return '/login';
      }

      // Redirect logged-in users.
      if (isLoggedIn && (isAuthRoute || currentLocation == '/loading')) {
        return '/home';
      }

      return null;
    },

    routes: [
      GoRoute(
        path: '/loading',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: '/auth-error',
        builder: (context, state) {
          final authState = ref.read(authViewModelProvider);

          return AppError(
            message: ErrorHandler.getMessage(authState.error!),
            onRetry: () {
              ref.invalidate(authViewModelProvider);
            },
          );
        },
      ),
      GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
      GoRoute(
        path: '/signup',
        builder: (context, state) => const SignupScreen(),
      ),
      GoRoute(
        path: '/home',
        builder: (context, state) => const UserHomeScreen(),
      ),
      GoRoute(
        path: '/verify-otp',
        builder: (context, state) {
          final email = state.extra;

          if (email is! String || email.isEmpty) {
            return const LoginScreen();
          }

          return OtpVerificationScreen(email: email);
        },
      ),
      GoRoute(
        path: '/profile',
        builder: (context, state) => const ProfileScreen(),
      ),
      GoRoute(
        path: '/edit-profile',
        builder: (context, state) {
          final profile = state.extra;

          if (profile is! ProfileModel) {
            return const ProfileScreen();
          }

          return EditProfileScreen(profile: profile);
        },
      ),

      // User catalog route.
      GoRoute(
        path: '/catalog',
        builder: (context, state) => const CatalogScreen(),
      ),
    ],
  );

  ref.onDispose(() {
    router.dispose();
    authRefreshNotifier.dispose();
  });

  return router;
});
