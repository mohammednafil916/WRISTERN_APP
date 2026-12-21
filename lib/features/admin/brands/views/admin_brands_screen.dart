import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:wristern_app/core/constants/app_colors.dart';
import 'package:wristern_app/features/shared/brands/viewmodels/brand_viewmodel.dart';
import 'package:wristern_app/features/admin/brands/widgets/admin_brand_card.dart';
import 'package:wristern_app/features/admin/brands/widgets/brand_empty_state.dart';

class AdminBrandsScreen extends ConsumerWidget {
  const AdminBrandsScreen({super.key});

  Future<void> _openBrandForm(
    BuildContext context,
    Map<String, dynamic>? brand,
  ) async {
    await context.push(
      '/admin/brands/${brand == null ? 'add' : 'edit'}',
      extra: brand,
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    Map<String, dynamic> brand,
  ) async {
    final brandName = brand['name'] as String? ?? 'this brand';

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppColors.surface,
          title: const Text('Delete Brand?'),
          content: Text(
            'Are you sure you want to delete "$brandName"?\n\n'
            'Brands linked to existing products cannot be deleted.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text(
                'Delete',
                style: TextStyle(color: Colors.redAccent),
              ),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !context.mounted) return;

    try {
      final isDeleted = await ref
          .read(brandViewModelProvider.notifier)
          .deleteBrand(brand['id'].toString());

      if (!context.mounted) return;

      if (isDeleted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Brand deleted successfully.'),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Brand could not be deleted.'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (error) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Unable to delete brand: $error'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final brandsAsync = ref.watch(brandViewModelProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Brands'),
        actions: [
          IconButton(
            tooltip: 'Refresh brands',
            onPressed: () {
              ref.invalidate(brandViewModelProvider);
            },
            icon: const Icon(Icons.refresh),
          ),
          const SizedBox(width: 8),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openBrandForm(context, null),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.black,
        icon: const Icon(Icons.add),
        label: const Text('Add Brand'),
      ),
      body: brandsAsync.when(
        loading: () => const Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
        error: (error, stackTrace) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.error_outline,
                  size: 42,
                  color: Colors.redAccent,
                ),
                const SizedBox(height: 12),
                const Text(
                  'Unable to load brands.',
                  style: TextStyle(fontSize: 16),
                ),
                const SizedBox(height: 8),
                Text(
                  error.toString(),
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.grey),
                ),
                const SizedBox(height: 16),
                ElevatedButton.icon(
                  onPressed: () {
                    ref.invalidate(brandViewModelProvider);
                  },
                  icon: const Icon(Icons.refresh),
                  label: const Text('Try Again'),
                ),
              ],
            ),
          ),
        ),
        data: (brands) {
          if (brands.isEmpty) {
            return BrandEmptyState(
              onAddBrand: () => _openBrandForm(context, null),
            );
          }

          return RefreshIndicator(
            color: AppColors.primary,
            onRefresh: () async {
              ref.invalidate(brandViewModelProvider);
              await ref.read(brandViewModelProvider.future);
            },
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
              children: [
                Text(
                  '${brands.length} ${brands.length == 1 ? 'Brand' : 'Brands'}',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 16),
                ...brands.map((brand) {
                  return AdminBrandCard(
                    brand: brand,
                    onEdit: () => _openBrandForm(context, brand),
                    onDelete: () => _confirmDelete(context, ref, brand),
                  );
                }),
              ],
            ),
          );
        },
      ),
    );
  }
}
