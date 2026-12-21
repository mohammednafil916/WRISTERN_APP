import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wristern_app/core/constants/app_colors.dart';
import 'package:wristern_app/features/shared/banners/models/banner_model.dart';
import 'package:wristern_app/features/admin/banners/viewmodels/admin_banner_view_model.dart';
import 'package:wristern_app/features/admin/banners/widgets/admin_banner_card.dart';
import 'package:wristern_app/features/admin/banners/widgets/banner_empty_state.dart';

class AdminBannersScreen extends ConsumerWidget {
  const AdminBannersScreen({super.key});

  Future<void> _openBannerForm(
    BuildContext context,
    BannerModel? banner,
  ) async {
    await context.push(
      '/admin/banners/${banner == null ? 'add' : 'edit'}',
      extra: banner,
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    BannerModel banner,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppColors.surface,
          title: const Text('Delete Banner?'),
          content: Text(
            'Are you sure you want to delete "${banner.title}"?\n\n'
            'This action cannot be undone.',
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
      await ref.read(bannerRepositoryProvider).deleteBanner(banner.id);

      await ref.read(adminBannerViewModelProvider.notifier).refreshBanners();

      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Banner deleted successfully.'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (error) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Unable to delete banner: $error'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bannersAsync = ref.watch(adminBannerViewModelProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Banners'),
        actions: [
          IconButton(
            tooltip: 'Refresh banners',
            onPressed: () {
              ref.read(adminBannerViewModelProvider.notifier).refreshBanners();
            },
            icon: const Icon(Icons.refresh),
          ),
          const SizedBox(width: 8),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openBannerForm(context, null),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.black,
        icon: const Icon(Icons.add),
        label: const Text('Add Banner'),
      ),
      body: bannersAsync.when(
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
                  'Unable to load banners.',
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
                    ref
                        .read(adminBannerViewModelProvider.notifier)
                        .refreshBanners();
                  },
                  icon: const Icon(Icons.refresh),
                  label: const Text('Try Again'),
                ),
              ],
            ),
          ),
        ),
        data: (banners) {
          if (banners.isEmpty) {
            return BannerEmptyState(
              onAddBanner: () => _openBannerForm(context, null),
            );
          }

          return RefreshIndicator(
            color: AppColors.primary,
            onRefresh: () => ref
                .read(adminBannerViewModelProvider.notifier)
                .refreshBanners(),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
              children: [
                Text(
                  '${banners.length} ${banners.length == 1 ? 'Banner' : 'Banners'}',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 16),
                ...banners.map(
                  (banner) => AdminBannerCard(
                    banner: banner,
                    onEdit: () => _openBannerForm(context, banner),
                    onDelete: () => _confirmDelete(context, ref, banner),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
