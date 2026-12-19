import 'package:material_ui/material_ui.dart';
import 'package:wristern_app/features/admin/categories/models/admin_category_model.dart';

class CategoryFormFields extends StatelessWidget {
  final TextEditingController nameController;
  final TextEditingController slugController;
  final TextEditingController sortOrderController;
  final List<AdminCategoryModel> categories;
  final String? selectedParentId;
  final String? editingCategoryId;
  final ValueChanged<String?> onParentChanged;

  const CategoryFormFields({
    super.key,
    required this.nameController,
    required this.slugController,
    required this.sortOrderController,
    required this.categories,
    required this.selectedParentId,
    this.editingCategoryId,
    required this.onParentChanged,
  });

  // Generate a URL-friendly slug from the category name.
  String _generateSlug(String value) {
    return value
        .toLowerCase()
        .trim()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
        .replaceAll(RegExp(r'^-+|-+$'), '');
  }

  Set<String> _getDisallowedParentIds() {
    final disallowedIds = <String>{};

    if (editingCategoryId == null) {
      return disallowedIds;
    }

    disallowedIds.add(editingCategoryId!);

    bool foundChild;

    do {
      foundChild = false;

      for (final category in categories) {
        if (category.parentId != null &&
            disallowedIds.contains(category.parentId) &&
            !disallowedIds.contains(category.id)) {
          disallowedIds.add(category.id);
          foundChild = true;
        }
      }
    } while (foundChild);

    return disallowedIds;
  }

  @override
  Widget build(BuildContext context) {
    final disallowedParentIds = _getDisallowedParentIds();

    final availableParents = categories
        .where((category) => !disallowedParentIds.contains(category.id))
        .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextFormField(
          controller: nameController,
          decoration: const InputDecoration(
            labelText: 'Category Name',
            hintText: 'e.g. Analog Watches',
            prefixIcon: Icon(Icons.category_outlined),
          ),
          textCapitalization: TextCapitalization.words,
          onChanged: (value) {
            slugController.text = _generateSlug(value);
          },
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'Please enter a category name.';
            }
            return null;
          },
        ),
        const SizedBox(height: 16),

        TextFormField(
          controller: slugController,
          decoration: const InputDecoration(
            labelText: 'Category Slug',
            hintText: 'e.g. analog-watches',
            prefixIcon: Icon(Icons.link),
          ),
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'Please enter a category slug.';
            }

            if (!RegExp(r'^[a-z0-9]+(?:-[a-z0-9]+)*$')
                .hasMatch(value.trim().toLowerCase())) {
              return 'Use lowercase letters, numbers and hyphens only.';
            }

            return null;
          },
        ),
        const SizedBox(height: 16),

        DropdownButtonFormField<String>(
          initialValue: selectedParentId,
          decoration: const InputDecoration(
            labelText: 'Parent Category (Optional)',
            prefixIcon: Icon(Icons.account_tree_outlined),
          ),
          items: [
            const DropdownMenuItem<String>(
              value: null,
              child: Text('No Parent Category'),
            ),
            ...availableParents.map(
              (category) => DropdownMenuItem<String>(
                value: category.id,
                child: Text(category.name),
              ),
            ),
          ],
          onChanged: onParentChanged,
        ),
        const SizedBox(height: 16),

        TextFormField(
          controller: sortOrderController,
          decoration: const InputDecoration(
            labelText: 'Display Order',
            hintText: '0',
            prefixIcon: Icon(Icons.sort),
          ),
          keyboardType: TextInputType.number,
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'Please enter a display order.';
            }

            final order = int.tryParse(value.trim());

            if (order == null) {
              return 'Enter a valid whole number.';
            }

            if (order < 0) {
              return 'Display order cannot be negative.';
            }

            return null;
          },
        ),
      ],
    );
  }
}
