import 'package:material_ui/material_ui.dart';
import 'package:wristern_app/core/constants/app_colors.dart';
import 'package:wristern_app/features/user/catalog/models/category_model.dart';
import 'package:wristern_app/features/admin/products/widgets/admin_product_form_field.dart';
import 'package:wristern_app/features/admin/products/widgets/admin_product_dropdown.dart';

class AddProductFormSections extends StatelessWidget {
  final TextEditingController nameController;
  final TextEditingController referenceController;
  final TextEditingController descriptionController;
  final TextEditingController movementController;
  final TextEditingController diameterController;
  final TextEditingController waterResistanceController;
  final TextEditingController priceController;
  final TextEditingController stockController;
  final List<Map<String, dynamic>> brands;
  final List<CategoryModel> categories;
  final String? selectedBrandId;
  final String? selectedCategoryId;
  final ValueChanged<String?> onBrandChanged;
  final ValueChanged<String?> onCategoryChanged;
  final FormFieldValidator<String>? requiredValidator;
  final FormFieldValidator<String>? priceValidator;
  final FormFieldValidator<String>? stockValidator;
  final FormFieldValidator<String>? diameterValidator;
  final Widget imagePicker;

  const AddProductFormSections({
    super.key,
    required this.nameController,
    required this.referenceController,
    required this.descriptionController,
    required this.movementController,
    required this.diameterController,
    required this.waterResistanceController,
    required this.priceController,
    required this.stockController,
    required this.brands,
    required this.categories,
    required this.selectedBrandId,
    required this.selectedCategoryId,
    required this.onBrandChanged,
    required this.onCategoryChanged,
    required this.requiredValidator,
    required this.priceValidator,
    required this.stockValidator,
    required this.diameterValidator,
    required this.imagePicker,
  });

  Widget _sectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        color: AppColors.primary,
        fontSize: 18,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget _spacing([double height = 18]) {
    return SizedBox(height: height);
  }

  Widget _buildBasicInformation() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle('Basic Information'),
        _spacing(20),
        AdminProductFormField(
          label: 'Product Name *',
          hint: 'Enter product name',
          controller: nameController,
          validator: requiredValidator,
        ),
        _spacing(),
        AdminProductFormField(
          label: 'Reference Number *',
          hint: 'Enter unique reference number',
          controller: referenceController,
          validator: requiredValidator,
        ),
        _spacing(),
        AdminProductDropdown(
          key: ValueKey('brand-$selectedBrandId'),
          label: 'Brand *',
          hint: 'Select brand',
          value: selectedBrandId,
          items: brands.map((brand) {
            return DropdownMenuItem<String>(
              value: brand['id'].toString(),
              child: Text(brand['name'].toString()),
            );
          }).toList(),
          onChanged: onBrandChanged,
          validator: (value) {
            if (value == null) return 'Please select a brand.';
            return null;
          },
        ),
        _spacing(),
        AdminProductDropdown(
          key: ValueKey('category-$selectedCategoryId'),
          label: 'Category *',
          hint: 'Select category',
          value: selectedCategoryId,
          items: categories.map((category) {
            return DropdownMenuItem<String>(
              value: category.id,
              child: Text(category.name),
            );
          }).toList(),
          onChanged: onCategoryChanged,
          validator: (value) {
            if (value == null) return 'Please select a category.';
            return null;
          },
        ),
        _spacing(),
        AdminProductFormField(
          label: 'Description',
          hint: 'Enter product description',
          controller: descriptionController,
          maxLines: 4,
        ),
      ],
    );
  }

  Widget _buildSpecifications() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle('Watch Specifications'),
        _spacing(20),
        AdminProductFormField(
          label: 'Movement Type',
          hint: 'e.g. Automatic, Quartz',
          controller: movementController,
        ),
        _spacing(),
        AdminProductFormField(
          label: 'Case Diameter (mm)',
          hint: 'e.g. 42',
          controller: diameterController,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          validator: diameterValidator,
        ),
        _spacing(),
        AdminProductFormField(
          label: 'Water Resistance',
          hint: 'e.g. 100m, 10 ATM',
          controller: waterResistanceController,
        ),
      ],
    );
  }

  Widget _buildPricingAndInventory() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle('Pricing and Inventory'),
        _spacing(20),
        AdminProductFormField(
          label: 'Price (INR) *',
          hint: 'Enter product price',
          controller: priceController,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          validator: priceValidator,
        ),
        _spacing(),
        AdminProductFormField(
          label: 'Initial Stock Quantity *',
          hint: 'Enter available quantity',
          controller: stockController,
          keyboardType: TextInputType.number,
          validator: stockValidator,
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildBasicInformation(),
        _spacing(28),
        _buildSpecifications(),
        _spacing(28),
        imagePicker,
        _spacing(28),
        _buildPricingAndInventory(),
      ],
    );
  }
}
