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
import 'package:wristern_app/features/shared/profile/models/profile_model.dart';
import 'package:wristern_app/features/shared/profile/viewmodels/profile_viewmodel.dart';
import 'package:wristern_app/features/shared/products/models/product_model.dart';
import 'package:wristern_app/features/shared/orders/models/order_model.dart';
import 'package:wristern_app/features/shared/banners/models/banner_model.dart';
import 'package:wristern_app/features/user/home/views/user_home_screen.dart';
import 'package:wristern_app/features/user/profile/views/profile_screen.dart';
import 'package:wristern_app/features/user/profile/views/edit_profile_screen.dart';
import 'package:wristern_app/features/user/catalog/views/catalog_screen.dart';
import 'package:wristern_app/features/user/catalog/views/product_details_screen.dart';
import 'package:wristern_app/features/user/catalog/models/catalog_filter_model.dart';
import 'package:wristern_app/features/user/orders/views/orders_screen.dart';
import 'package:wristern_app/features/user/orders/views/order_details_screen.dart';
import 'package:wristern_app/features/user/navigation/views/user_navigation_shell.dart';
import 'package:wristern_app/features/user/favorites/views/favorites_screen.dart';
import 'package:wristern_app/features/user/cart/views/cart_screen.dart';
import 'package:wristern_app/features/user/cart/models/cart_item_model.dart';
import 'package:wristern_app/features/user/addresses/views/addresses_screen.dart';
import 'package:wristern_app/features/user/addresses/views/address_form_screen.dart';
import 'package:wristern_app/features/user/addresses/models/address_model.dart';
import 'package:wristern_app/features/user/checkout/views/checkout_screen.dart';
import 'package:wristern_app/features/admin/dashboard/views/admin_dashboard_screen.dart';
import 'package:wristern_app/features/admin/navigation/views/admin_navigation_shell.dart';
import 'package:wristern_app/features/admin/products/views/admin_products_screen.dart';
import 'package:wristern_app/features/admin/products/views/add_product_screen.dart';
import 'package:wristern_app/features/admin/products/views/admin_product_details_screen.dart';
import 'package:wristern_app/features/admin/categories/models/admin_category_model.dart';
import 'package:wristern_app/features/admin/categories/views/admin_categories_screen.dart';
import 'package:wristern_app/features/admin/categories/views/category_form_screen.dart';
import 'package:wristern_app/features/admin/brands/views/admin_brands_screen.dart';
import 'package:wristern_app/features/admin/brands/views/brand_form_screen.dart';
import 'package:wristern_app/features/admin/inventory/views/admin_inventory_screen.dart';
import 'package:wristern_app/features/admin/orders/views/admin_orders_screen.dart';
import 'package:wristern_app/features/admin/orders/views/admin_order_details_screen.dart';
import 'package:wristern_app/features/admin/banners/views/admin_banners_screen.dart';
import 'package:wristern_app/features/admin/banners/views/admin_banner_form_screen.dart';
import 'package:wristern_app/features/admin/profile/views/admin_profile_screen.dart';

class AuthRefreshNotifier extends ChangeNotifier {
  void refresh() {
    notifyListeners();
  }
}

final appRouterProvider = Provider<GoRouter>((ref) {
  final authRefreshNotifier = AuthRefreshNotifier();

  // Refresh navigation when authentication changes.
  ref.listen(authViewModelProvider, (previous, next) {
    authRefreshNotifier.refresh();
  });

  // Refresh navigation when the user's profile or role changes.
  ref.listen(profileViewModelProvider, (previous, next) {
    authRefreshNotifier.refresh();
  });

  final router = GoRouter(
    initialLocation: '/loading',
    refreshListenable: authRefreshNotifier,

    redirect: (context, state) {
      final currentLocation = state.matchedLocation;

      final authState = ref.read(authViewModelProvider);
      final profileState = ref.read(profileViewModelProvider);

      final isAuthRoute =
          currentLocation == '/login' ||
          currentLocation == '/signup' ||
          currentLocation == '/verify-otp';

      // Authentication error.
      if (authState.hasError) {
        return currentLocation == '/auth-error' ? null : '/auth-error';
      }

      // Wait for authentication.
      if (authState.isLoading) {
        return currentLocation == '/loading' ? null : '/loading';
      }

      final session = authState.value?.session;
      final isLoggedIn = session != null;

      // Send logged-out users to login.
      if (!isLoggedIn) {
        if (isAuthRoute) return null;
        return '/login';
      }

      // Wait for the logged-in user's profile.
      if (profileState.isLoading) {
        return currentLocation == '/loading' ? null : '/loading';
      }

      // Profile loading error.
      if (profileState.hasError) {
        return currentLocation == '/profile-error' ? null : '/profile-error';
      }

      final profile = profileState.value;

      // A logged-in account must have a profile.
      if (profile == null) {
        return currentLocation == '/profile-error' ? null : '/profile-error';
      }

      final role = profile.role.toLowerCase();

      // Admin account.
      if (role == 'admin') {
        if (currentLocation.startsWith('/admin')) {
          return null;
        }

        return '/admin';
      }

      // User account.
      if (role == 'user') {
        if (isAuthRoute ||
            currentLocation == '/loading' ||
            currentLocation.startsWith('/admin') ||
            currentLocation == '/profile-error') {
          return '/home';
        }

        return null;
      }

      // Unknown role.
      return currentLocation == '/access-denied' ? null : '/access-denied';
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

      GoRoute(
        path: '/profile-error',
        builder: (context, state) {
          final profileState = ref.read(profileViewModelProvider);

          return AppError(
            message: profileState.hasError
                ? ErrorHandler.getMessage(profileState.error!)
                : 'Your profile could not be found. Please contact support.',
            onRetry: () {
              ref.invalidate(profileViewModelProvider);
            },
          );
        },
      ),

      GoRoute(
        path: '/access-denied',
        builder: (context, state) {
          return const Scaffold(
            backgroundColor: Color(0xFF121212),
            body: Center(
              child: Text(
                'Access Denied',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          );
        },
      ),

      GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),

      GoRoute(
        path: '/signup',
        builder: (context, state) => const SignupScreen(),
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

      // Admin Navigation.
      ShellRoute(
        builder: (context, state, child) {
          return AdminNavigationShell(child: child);
        },
        routes: [
          GoRoute(
            path: '/admin',
            builder: (context, state) => const AdminDashboardScreen(),
          ),

          // Admin Products.
          GoRoute(
            path: '/admin/products',
            builder: (context, state) => const AdminProductsScreen(),
          ),

          GoRoute(
            path: '/admin/products/add',
            builder: (context, state) => const AddProductScreen(),
          ),

          GoRoute(
            path: '/admin/products/details',
            builder: (context, state) {
              final product = state.extra;

              if (product is! ProductModel) {
                return const AdminProductsScreen();
              }

              return AdminProductDetailsScreen(product: product);
            },
          ),

          GoRoute(
            path: '/admin/products/edit',
            builder: (context, state) {
              final product = state.extra;

              if (product is! ProductModel) {
                return const AdminProductsScreen();
              }

              return AddProductScreen(product: product);
            },
          ),

          // Admin Brands.
          GoRoute(
            path: '/admin/brands',
            builder: (context, state) => const AdminBrandsScreen(),
          ),

          GoRoute(
            path: '/admin/brands/add',
            builder: (context, state) => const BrandFormScreen(),
          ),

          GoRoute(
            path: '/admin/brands/edit',
            builder: (context, state) {
              final brand = state.extra;

              if (brand is! Map<String, dynamic>) {
                return const AdminBrandsScreen();
              }

              return BrandFormScreen(brand: brand);
            },
          ),

          // Admin Categories.
          GoRoute(
            path: '/admin/categories',
            builder: (context, state) => const AdminCategoriesScreen(),
          ),

          GoRoute(
            path: '/admin/categories/add',
            builder: (context, state) => const CategoryFormScreen(),
          ),

          GoRoute(
            path: '/admin/categories/edit',
            builder: (context, state) {
              final category = state.extra;

              if (category is! AdminCategoryModel) {
                return const AdminCategoriesScreen();
              }

              return CategoryFormScreen(category: category);
            },
          ),

          // Admin Inventory.
          GoRoute(
            path: '/admin/inventory',
            builder: (context, state) => const AdminInventoryScreen(),
          ),

          // Admin Orders.
          GoRoute(
            path: '/admin/orders',
            builder: (context, state) => const AdminOrdersScreen(),
          ),

          GoRoute(
            path: '/admin/orders/details',
            builder: (context, state) {
              final orderId = state.extra;

              if (orderId is! String || orderId.isEmpty) {
                return const AdminOrdersScreen();
              }

              return AdminOrderDetailsScreen(orderId: orderId);
            },
          ),

          // Admin Banners.
          GoRoute(
            path: '/admin/banners',
            builder: (context, state) => const AdminBannersScreen(),
          ),

          GoRoute(
            path: '/admin/banners/add',
            builder: (context, state) => const AdminBannerFormScreen(),
          ),

          GoRoute(
            path: '/admin/banners/edit',
            builder: (context, state) {
              final banner = state.extra;

              if (banner is! BannerModel) {
                return const AdminBannersScreen();
              }

              return AdminBannerFormScreen(banner: banner);
            },
          ),

          // Admin Profile.
          GoRoute(
            path: '/admin/profile',
            builder: (context, state) => const AdminProfileScreen(),
          ),

          GoRoute(
            path: '/admin/profile/edit',
            builder: (context, state) {
              final profile = state.extra;

              if (profile is! ProfileModel) {
                return const AdminProfileScreen();
              }

              return EditProfileScreen(profile: profile);
            },
          ),
        ],
      ),

      // User Navigation.
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return UserNavigationShell(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/home',
                builder: (context, state) => const UserHomeScreen(),
              ),
            ],
          ),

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

          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/orders',
                builder: (context, state) => const OrdersScreen(),
              ),
            ],
          ),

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

      GoRoute(
        path: '/favorites',
        builder: (context, state) => const FavoritesScreen(),
      ),

      GoRoute(path: '/cart', builder: (context, state) => const CartScreen()),

      GoRoute(
        path: '/checkout',
        builder: (context, state) {
          final item = state.extra;

          return CheckoutScreen(
            directPurchaseItem: item is CartItemModel ? item : null,
          );
        },
      ),

      GoRoute(
        path: '/addresses',
        builder: (context, state) => const AddressesScreen(),
      ),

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
