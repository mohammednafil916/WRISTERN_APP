import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wristern_app/features/auth/viewmodels/auth_viewmodel.dart';
import 'package:wristern_app/features/auth/views/login_screen.dart';
import 'package:wristern_app/features/auth/views/signup_screen.dart';
import 'package:wristern_app/features/user/home/views/user_home_screen.dart';
import 'package:wristern_app/app/startup/splash_screen.dart';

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

      // Wait until the initial authentication check finishes.
      if (authState.isLoading) {
        return currentLocation == '/loading' ? null : '/loading';
      }

      final session = authState.value?.session;
      final isLoggedIn = session != null;

      final isAuthRoute =
          currentLocation == '/login' || currentLocation == '/signup';

      // Send logged-out users to login.
      if (!isLoggedIn && !isAuthRoute) {
        return '/login';
      }

      // Send logged-in users to home.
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
      GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
      GoRoute(
        path: '/signup',
        builder: (context, state) => const SignupScreen(),
      ),
      GoRoute(
        path: '/home',
        builder: (context, state) => const UserHomeScreen(),
      ),
    ],
  );

  ref.onDispose(() {
    router.dispose();
    authRefreshNotifier.dispose();
  });

  return router;
});
