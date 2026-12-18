import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:wristern_app/app/router/app_router.dart';
import 'package:wristern_app/app/theme/app_theme.dart';
import 'package:wristern_app/core/config/supabase_config.dart';
import 'package:wristern_app/core/errors/error_handler.dart';
import 'package:wristern_app/core/widgets/app_error.dart';
import 'package:wristern_app/app/startup/splash_screen.dart';

class AppStartup extends ConsumerStatefulWidget {
  const AppStartup({super.key});

  @override
  ConsumerState<AppStartup> createState() => _AppStartupState();
}

class _AppStartupState extends ConsumerState<AppStartup> {
  late Future<void> _initialization;

  @override
  void initState() {
    super.initState();
    _initialization = _initializeApp();
  }

  Future<void> _initializeApp() async {
    // Keep the splash screen visible for 3 seconds.
    final minimumSplashDuration = Future.delayed(const Duration(seconds: 3));

    // Initialize local storage.
    await SharedPreferences.getInstance();

    await Hive.initFlutter();

    await Hive.openBox('catalog_cache_box');
    await Hive.openBox('guest_cart_box');

    // Initialize Supabase.
    await Supabase.initialize(
      url: SupabaseConfig.supabaseUrl,
      publishableKey: SupabaseConfig.publishableKey,
    );

    await minimumSplashDuration;
  }

  void _retryInitialization() {
    setState(() {
      _initialization = _initializeApp();
    });
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<void>(
      future: _initialization,
      builder: (context, snapshot) {
        // Show splash screen while initializing.
        if (snapshot.connectionState != ConnectionState.done) {
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            initialRoute: '/',
            theme: AppTheme.darkTheme,
            home: const SplashScreen(),
          );
        }

        // Show error screen if initialization fails.
        if (snapshot.hasError) {
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            initialRoute: '/',
            theme: AppTheme.darkTheme,
            home: AppError(
              message: ErrorHandler.getMessage(snapshot.error!),
              onRetry: _retryInitialization,
            ),
          );
        }

        // Launch the main application.
        return MaterialApp.router(
          title: 'WRISTERN',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.darkTheme,
          routerConfig: ref.watch(appRouterProvider),
        );
      },
    );
  }
}
