import 'package:material_ui/material_ui.dart';

class BrandEmptyState extends StatelessWidget {
  final VoidCallback onAddBrand;

  const BrandEmptyState({super.key, required this.onAddBrand});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.branding_watermark_outlined,
              size: 64,
              color: Colors.grey.shade600,
            ),
            const SizedBox(height: 16),
            const Text(
              'No Brands Yet',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'Add your first brand to start organizing your watches.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: onAddBrand,
              icon: const Icon(Icons.add),
              label: const Text('Add Brand'),
            ),
          ],
        ),
      ),
    );
  }
}
