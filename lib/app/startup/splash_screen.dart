import 'package:material_ui/material_ui.dart';
import 'package:wristern_app/core/constants/app_colors.dart';
import 'package:wristern_app/core/constants/app_constants.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.watch, size: 64, color: AppColors.primary),

            const SizedBox(height: 24),

            Text(
              AppConstants.appName,
              style: Theme.of(context).textTheme.displayLarge
                  ?.copyWith(color: AppColors.primary),
            ),

            const SizedBox(height: 8),

            Text(
              AppConstants.tagline,
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(color: AppColors.textSecondary),
            ),

            const SizedBox(height: 48),

            const CircularProgressIndicator(
              color: AppColors.primary,
              strokeWidth: 2,
            ),

            const SizedBox(height: 16),

            Text(
              'Preparing your experience...',
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: AppColors.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}
