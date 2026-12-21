import 'package:material_ui/material_ui.dart';
import 'package:wristern_app/core/constants/app_colors.dart';

class AdminSidebar extends StatelessWidget {
  final String selectedPath;
  final ValueChanged<String> onDestinationSelected;

  const AdminSidebar({
    super.key,
    required this.selectedPath,
    required this.onDestinationSelected,
  });

  static const List<Map<String, dynamic>> _destinations = [
    {'title': 'Dashboard', 'path': '/admin', 'icon': Icons.dashboard_outlined},
    {
      'title': 'Products',
      'path': '/admin/products',
      'icon': Icons.watch_outlined,
    },
    {
      'title': 'Brands',
      'path': '/admin/brands',
      'icon': Icons.branding_watermark_outlined,
    },
    {
      'title': 'Categories',
      'path': '/admin/categories',
      'icon': Icons.category_outlined,
    },
    {
      'title': 'Inventory',
      'path': '/admin/inventory',
      'icon': Icons.inventory_2_outlined,
    },
    {
      'title': 'Orders',
      'path': '/admin/orders',
      'icon': Icons.shopping_bag_outlined,
    },
    {
      'title': 'Banners',
      'path': '/admin/banners',
      'icon': Icons.image_outlined,
    },
    {
      'title': 'Profile',
      'path': '/admin/profile',
      'icon': Icons.person_outline,
    },
  ];

  bool _isDestinationSelected(String path) {
    if (path == '/admin') {
      return selectedPath == path;
    }

    return selectedPath == path || selectedPath.startsWith('$path/');
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 250,
      color: AppColors.surface,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.all(24),
            child: Text(
              'WRISTERN',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 22,
                fontWeight: FontWeight.bold,
                letterSpacing: 2,
              ),
            ),
          ),
          const Divider(color: Colors.white12),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              itemCount: _destinations.length,
              itemBuilder: (context, index) {
                final destination = _destinations[index];
                final path = destination['path'] as String;
                final isSelected = _isDestinationSelected(path);

                return Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Material(
                    color: Colors.transparent,
                    borderRadius: BorderRadius.circular(10),
                    child: ListTile(
                      selected: isSelected,
                      selectedColor: Theme.of(context).colorScheme.primary,
                      selectedTileColor: Theme.of(context).colorScheme.primary
                          .withValues(alpha: 0.12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      leading: Icon(destination['icon'] as IconData),
                      title: Text(destination['title'] as String),
                      onTap: () => onDestinationSelected(path),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
