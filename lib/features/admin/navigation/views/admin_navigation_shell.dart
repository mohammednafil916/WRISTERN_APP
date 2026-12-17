import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:wristern_app/core/constants/app_colors.dart';
import 'package:wristern_app/features/admin/navigation/widgets/admin_sidebar.dart';

class AdminNavigationShell extends StatelessWidget {
  final Widget child;

  const AdminNavigationShell({super.key, required this.child});

  void _navigate(BuildContext context, String path) {
    context.go(path);
  }

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).uri.path;

    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth >= 900;

        // Desktop layout.
        if (isDesktop) {
          return Scaffold(
            backgroundColor: AppColors.background,
            body: Row(
              children: [
                // Permanent sidebar.
                AdminSidebar(
                  selectedPath: location,
                  onDestinationSelected: (path) {
                    _navigate(context, path);
                  },
                ),

                // Main content area.
                Expanded(
                  child: Column(
                    children: [
                      // Desktop header.
                      Container(
                        height: 64,
                        width: double.infinity,
                        alignment: Alignment.centerLeft,
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        color: AppColors.surface,
                        child: const Text(
                          'WRISTERN Admin',
                          style: TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),

                      // Selected page.
                      Expanded(child: child),
                    ],
                  ),
                ),
              ],
            ),
          );
        }

        // Mobile layout.
        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            title: const Text('WRISTERN Admin'),
            backgroundColor: AppColors.surface,
            foregroundColor: AppColors.textPrimary,
          ),
          drawer: Drawer(
            backgroundColor: AppColors.surface,
            child: AdminSidebar(
              selectedPath: location,
              onDestinationSelected: (path) {
                Navigator.pop(context);
                _navigate(context, path);
              },
            ),
          ),
          body: child,
        );
      },
    );
  }
}
