import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:wristern_app/features/user/navigation/widgets/user_bottom_navigation.dart';

class UserNavigationShell extends StatelessWidget {
  final StatefulNavigationShell navigationShell;

  const UserNavigationShell({super.key, required this.navigationShell});

  void _onDestinationSelected(int index) {
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: UserBottomNavigation(
        currentIndex: navigationShell.currentIndex,
        onTap: _onDestinationSelected,
      ),
    );
  }
}
