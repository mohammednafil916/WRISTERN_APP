import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:wristern_app/core/config/supabase_config.dart';
import 'package:wristern_app/core/errors/error_handler.dart';
import 'package:wristern_app/core/widgets/app_error.dart';
import 'package:wristern_app/app/splash/splash_screen.dart';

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
    await Future.wait([
      Supabase.initialize(
        url: SupabaseConfig.supabaseUrl,
        publishableKey: SupabaseConfig.publishableKey,
      ),
      Future.delayed(const Duration(seconds: 3)),
    ]);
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

        return const Scaffold(body: Center(child: Text('WRISTERN')));
      },
    );
  }
}
