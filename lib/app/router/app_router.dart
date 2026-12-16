import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wristern_app/app/startup/splash_screen.dart';
import 'package:wristern_app/core/errors/error_handler.dart';
import 'package:wristern_app/core/widgets/app_error.dart';
import 'package:wristern_app/features/auth/viewmodels/auth_viewmodel.dart';
import 'package:wristern_app/features/auth/views/login_screen.dart';
import 'package:wristern_app/features/auth/views/signup_screen.dart';
import 'package:wristern_app/features/auth/views/otp_verification_screen.dart';
import 'package:wristern_app/features/user/home/views/user_home_screen.dart';
import 'package:wristern_app/features/user/profile/views/profile_screen.dart';
import 'package:wristern_app/features/user/profile/views/edit_profile_screen.dart';
import 'package:wristern_app/features/shared/profile/models/profile_model.dart';
import 'package:wristern_app/features/user/catalog/views/catalog_screen.dart';
import 'package:wristern_app/features/user/catalog/views/product_details_screen.dart';
import 'package:wristern_app/features/user/catalog/models/catalog_filter_model.dart';
import 'package:wristern_app/features/user/catalog/models/product_model.dart';
import 'package:wristern_app/features/user/orders/views/orders_screen.dart';
import 'package:wristern_app/features/user/orders/views/order_details_screen.dart';
import 'package:wristern_app/features/user/orders/models/order_model.dart';
import 'package:wristern_app/features/user/navigation/views/user_navigation_shell.dart';
import 'package:wristern_app/features/user/favorites/views/favorites_screen.dart';
import 'package:wristern_app/features/user/cart/views/cart_screen.dart';
import 'package:wristern_app/features/user/cart/models/cart_item_model.dart';
import 'package:wristern_app/features/user/addresses/views/addresses_screen.dart';
import 'package:wristern_app/features/user/addresses/views/address_form_screen.dart';
import 'package:wristern_app/features/user/addresses/models/address_model.dart';
import 'package:wristern_app/features/user/checkout/views/checkout_screen.dart';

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

    // Authentication redirect logic.
    redirect: (context, state) {
      final authState = ref.read(authViewModelProvider);
      final currentLocation = state.matchedLocation;

      if (authState.hasError) {
        return currentLocation == '/auth-error' ? null : '/auth-error';
      }

      if (authState.isLoading) {
        return currentLocation == '/loading' ? null : '/loading';
      }

      final session = authState.value?.session;
      final isLoggedIn = session != null;

      final isAuthRoute =
          currentLocation == '/login' ||
          currentLocation == '/signup' ||
          currentLocation == '/verify-otp';

      if (!isLoggedIn && !isAuthRoute) {
        return '/login';
      }

      if (isLoggedIn && (isAuthRoute || currentLocation == '/loading')) {
        return '/home';
      }

      return null;
    },

    routes: [
      // Splash screen.
      GoRoute(
        path: '/loading',
        builder: (context, state) => const SplashScreen(),
      ),

      // Authentication error screen.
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

      // Login.
      GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),

      // Signup.
      GoRoute(
        path: '/signup',
        builder: (context, state) => const SignupScreen(),
      ),

      // OTP verification.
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

      // Main user navigation.
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return UserNavigationShell(navigationShell: navigationShell);
        },
        branches: [
          // Home tab.
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/home',
                builder: (context, state) => const UserHomeScreen(),
              ),
            ],
          ),

          // Products tab.
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/catalog',
                builder: (context, state) {
                  final filters = state.extra;

                  return CatalogScreen(
                    initialFilters: filters is CatalogFilterModel
                        ? filters
                        : null,
                  );
                },
              ),
            ],
          ),

          // Orders tab.
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/orders',
                builder: (context, state) => const OrdersScreen(),
              ),
            ],
          ),

          // Profile tab.
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/profile',
                builder: (context, state) => const ProfileScreen(),
              ),
            ],
          ),
        ],
      ),

      // Order Details.
      GoRoute(
        path: '/order-details',
        builder: (context, state) {
          final order = state.extra;

          if (order is! OrderModel) {
            return const OrdersScreen();
          }

          return OrderDetailsScreen(order: order);
        },
      ),

      // Favorites.
      GoRoute(
        path: '/favorites',
        builder: (context, state) => const FavoritesScreen(),
      ),

      // Cart.
      GoRoute(path: '/cart', builder: (context, state) => const CartScreen()),

      // Checkout.
      GoRoute(
        path: '/checkout',
        builder: (context, state) {
          final item = state.extra;

          return CheckoutScreen(
            directPurchaseItem: item is CartItemModel ? item : null,
          );
        },
      ),

      // Saved addresses.
      GoRoute(
        path: '/addresses',
        builder: (context, state) => const AddressesScreen(),
      ),

      // Address form.
      GoRoute(
        path: '/address-form',
        builder: (context, state) {
          final address = state.extra;

          if (address is AddressModel) {
            return AddressFormScreen(address: address);
          }

          return const AddressFormScreen();
        },
      ),

      // Product Details.
      GoRoute(
        path: '/product-details',
        builder: (context, state) {
          final product = state.extra;

          if (product is! ProductModel) {
            return const CatalogScreen();
          }

          return ProductDetailsScreen(product: product);
        },
      ),

      // Edit Profile.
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
    ],
  );

  ref.onDispose(() {
    router.dispose();
    authRefreshNotifier.dispose();
  });

  return router;
});
