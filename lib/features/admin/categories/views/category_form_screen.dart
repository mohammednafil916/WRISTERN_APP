import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:wristern_app/core/constants/app_colors.dart';
import 'package:wristern_app/features/admin/categories/models/admin_category_model.dart';
import 'package:wristern_app/features/admin/categories/viewmodels/admin_category_view_model.dart';
import 'package:wristern_app/features/admin/categories/widgets/category_form_fields.dart';

class CategoryFormScreen extends ConsumerStatefulWidget {
  final AdminCategoryModel? category;

  const CategoryFormScreen({super.key, this.category});

  @override
  ConsumerState<CategoryFormScreen> createState() => _CategoryFormScreenState();
}

class _CategoryFormScreenState extends ConsumerState<CategoryFormScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameController;
  late final TextEditingController _slugController;
  late final TextEditingController _sortOrderController;

  String? _selectedParentId;
  bool _isSaving = false;

  bool get _isEditing => widget.category != null;

  @override
  void initState() {
    super.initState();

    final category = widget.category;

    _nameController = TextEditingController(text: category?.name ?? '');

    _slugController = TextEditingController(text: category?.slug ?? '');

    _sortOrderController = TextEditingController(
      text: category?.sortOrder.toString() ?? '0',
    );

    _selectedParentId = category?.parentId;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _slugController.dispose();
    _sortOrderController.dispose();
    super.dispose();
  }

  Future<void> _saveCategory() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isSaving = true;
    });

    try {
      final viewModel = ref.read(adminCategoryViewModelProvider.notifier);

      final name = _nameController.text.trim();
      final slug = _slugController.text.trim().toLowerCase();
      final sortOrder = int.parse(_sortOrderController.text.trim());

      if (_isEditing) {
        await viewModel.updateCategory(
          categoryId: widget.category!.id,
          name: name,
          slug: slug,
          parentId: _selectedParentId,
          sortOrder: sortOrder,
        );
      } else {
        await viewModel.addCategory(
          name: name,
          slug: slug,
          parentId: _selectedParentId,
          sortOrder: sortOrder,
        );
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isEditing
                ? 'Category updated successfully.'
                : 'Category added successfully.',
          ),
          backgroundColor: Colors.green,
        ),
      );

      context.pop();
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to save category: $error'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final categoriesAsync = ref.watch(adminCategoryViewModelProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Category' : 'Add Category'),
        leading: IconButton(
          onPressed: () => context.pop(),
          icon: const Icon(Icons.arrow_back),
        ),
      ),
      body: categoriesAsync.when(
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
                  color: Colors.redAccent,
                  size: 40,
                ),
                const SizedBox(height: 12),
                const Text('Unable to load categories.'),
                const SizedBox(height: 8),
                Text(error.toString(), textAlign: TextAlign.center),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () {
                    ref
                        .read(adminCategoryViewModelProvider.notifier)
                        .refreshCategories();
                  },
                  child: const Text('Try Again'),
                ),
              ],
            ),
          ),
        ),
        data: (categories) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _isEditing
                        ? 'Update category details'
                        : 'Create a new category',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Organize your watch products using categories.',
                    style: Theme.of(context).textTheme.bodyMedium
                        ?.copyWith(color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: 28),

                  CategoryFormFields(
                    nameController: _nameController,
                    slugController: _slugController,
                    sortOrderController: _sortOrderController,
                    categories: categories,
                    selectedParentId: _selectedParentId,
                    editingCategoryId: widget.category?.id,
                    onParentChanged: (value) {
                      setState(() {
                        _selectedParentId = value;
                      });
                    },
                  ),

                  const SizedBox(height: 32),

                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: _isSaving ? null : _saveCategory,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.black,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: _isSaving
                          ? const SizedBox(
                              height: 22,
                              width: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.black,
                              ),
                            )
                          : Text(
                              _isEditing
                                  ? 'Update Category'
                                  : 'Create Category',
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
