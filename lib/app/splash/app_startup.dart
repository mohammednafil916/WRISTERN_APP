import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:wristern_app/core/config/supabase_config.dart';
import 'package:wristern_app/core/errors/error_handler.dart';
import 'package:wristern_app/core/widgets/app_error.dart';
import 'package:wristern_app/app/splash/splash_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:wristern_app/features/auth/views/signup_screen.dart';

class AppStartup extends StatefulWidget {
  const AppStartup({super.key});

  @override
  State<AppStartup> createState() => _AppStartupState();
}

class _AppStartupState extends State<AppStartup> {
  late Future<void> _initialization;

  @override
  void initState() {
    super.initState();
    _initialization = _initializeSupabase();
  }

  Future<void> _initializeSupabase() async {
    final minimumSplashDuration = Future.delayed(const Duration(seconds: 2));

    await SharedPreferences.getInstance();

    await Hive.initFlutter();

    await Hive.openBox('catalog_cache_box');
    await Hive.openBox('guest_cart_box');

    await Supabase.initialize(
      url: SupabaseConfig.supabaseUrl,
      publishableKey: SupabaseConfig.publishableKey,
    );

    await minimumSplashDuration;
  }

  void _retryInitialization() {
    setState(() {
      _initialization = _initializeSupabase();
    });
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<void>(
      future: _initialization,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const SplashScreen();
        }

        if (snapshot.hasError) {
          return AppError(
            message: ErrorHandler.getMessage(snapshot.error!),
            onRetry: _retryInitialization,
          );
        }
        return const SignupScreen();
      },
    );
  }
}
