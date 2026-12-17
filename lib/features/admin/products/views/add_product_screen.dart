import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:wristern_app/core/constants/app_colors.dart';
import 'package:wristern_app/features/admin/products/viewmodels/admin_product_viewmodel.dart';
import 'package:wristern_app/features/admin/products/widgets/add_product_form_sections.dart';
import 'package:wristern_app/features/admin/products/widgets/product_image_picker.dart';
import 'package:wristern_app/features/brands/viewmodels/brand_viewmodel.dart';
import 'package:wristern_app/features/user/catalog/viewmodels/category_viewmodel.dart';

class AddProductScreen extends ConsumerStatefulWidget {
  const AddProductScreen({super.key});

  @override
  ConsumerState<AddProductScreen> createState() => _AddProductScreenState();
}

class _AddProductScreenState extends ConsumerState<AddProductScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _referenceController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _movementController = TextEditingController();
  final _diameterController = TextEditingController();
  final _waterResistanceController = TextEditingController();
  final _priceController = TextEditingController();
  final _stockController = TextEditingController();

  final List<XFile> _selectedImages = [];

  String? _selectedBrandId;
  String? _selectedCategoryId;

  bool _isSaving = false;

  @override
  void dispose() {
    _nameController.dispose();
    _referenceController.dispose();
    _descriptionController.dispose();
    _movementController.dispose();
    _diameterController.dispose();
    _waterResistanceController.dispose();
    _priceController.dispose();
    _stockController.dispose();
    super.dispose();
  }

  String? _requiredValidator(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'This field is required.';
    }

    return null;
  }

  String? _priceValidator(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter the price.';
    }

    final price = double.tryParse(value.trim());

    if (price == null || price < 0) {
      return 'Enter a valid price (0 or above).';
    }

    return null;
  }

  String? _stockValidator(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter the stock quantity.';
    }

    final stock = int.tryParse(value.trim());

    if (stock == null || stock < 0) {
      return 'Enter a valid whole number (0 or above).';
    }

    return null;
  }

  String? _diameterValidator(String? value) {
    if (value == null || value.trim().isEmpty) {
      return null;
    }

    final diameter = double.tryParse(value.trim());

    if (diameter == null || diameter <= 0) {
      return 'Enter a valid diameter.';
    }

    return null;
  }

  Future<void> _saveProduct() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedBrandId == null || _selectedCategoryId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a brand and category.')),
      );
      return;
    }

    setState(() => _isSaving = true);

    try {
      final viewModel = ref.read(adminProductViewModelProvider.notifier);

      // Upload selected images and collect their public URLs.
      final imageUrls = _selectedImages.isEmpty
          ? <String>[]
          : await viewModel.uploadProductImages(_selectedImages);

      // Save product details along with the image URLs.
      await viewModel.addProduct(
        brandId: _selectedBrandId!,
        categoryId: _selectedCategoryId!,
        name: _nameController.text.trim(),
        referenceNo: _referenceController.text.trim(),
        description: _optionalValue(_descriptionController),
        movementType: _optionalValue(_movementController),
        caseDiameterMm: _diameterController.text.trim().isEmpty
            ? null
            : double.parse(_diameterController.text.trim()),
        waterResistance: _optionalValue(_waterResistanceController),
        price: double.parse(_priceController.text.trim()),
        stockQty: int.parse(_stockController.text.trim()),
        imageUrls: imageUrls,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Product added successfully.'),
          backgroundColor: AppColors.success,
        ),
      );

      context.pop();
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Unable to add product: $error'),
          backgroundColor: AppColors.error,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  String? _optionalValue(TextEditingController controller) {
    final value = controller.text.trim();

    return value.isEmpty ? null : value;
  }

  void _updateBrand(String? value) {
    setState(() => _selectedBrandId = value);
  }

  void _updateCategory(String? value) {
    setState(() => _selectedCategoryId = value);
  }

  void _updateImages(List<XFile> images) {
    _selectedImages
      ..clear()
      ..addAll(images);
  }

  Widget _buildForm(
    List<Map<String, dynamic>> brands,
    List<dynamic> categories,
  ) {
    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 700),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AddProductFormSections(
                  nameController: _nameController,
                  referenceController: _referenceController,
                  descriptionController: _descriptionController,
                  movementController: _movementController,
                  diameterController: _diameterController,
                  waterResistanceController: _waterResistanceController,
                  priceController: _priceController,
                  stockController: _stockController,
                  brands: brands,
                  categories: categories.cast(),
                  selectedBrandId: _selectedBrandId,
                  selectedCategoryId: _selectedCategoryId,
                  onBrandChanged: _updateBrand,
                  onCategoryChanged: _updateCategory,
                  requiredValidator: _requiredValidator,
                  priceValidator: _priceValidator,
                  stockValidator: _stockValidator,
                  diameterValidator: _diameterValidator,
                  imagePicker: ProductImagePicker(
                    enabled: !_isSaving,
                    onChanged: _updateImages,
                  ),
                ),
                const SizedBox(height: 30),
                _buildSaveButton(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSaveButton() {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton(
        onPressed: _isSaving ? null : _saveProduct,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.background,
        ),
        child: _isSaving
            ? const SizedBox(
                height: 22,
                width: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.background,
                ),
              )
            : const Text(
                'Save Product',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final brandsState = ref.watch(brandViewModelProvider);
    final categoriesState = ref.watch(categoryViewModelProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Add Product'),
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.textPrimary,
      ),
      body: brandsState.when(
        loading: () => const Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
        error: (error, stackTrace) => Center(
          child: Text(
            'Unable to load brands: $error',
            style: const TextStyle(color: AppColors.error),
          ),
        ),
        data: (brands) => categoriesState.when(
          loading: () => const Center(
            child: CircularProgressIndicator(color: AppColors.primary),
          ),
          error: (error, stackTrace) => Center(
            child: Text(
              'Unable to load categories: $error',
              style: const TextStyle(color: AppColors.error),
            ),
          ),
          data: (categories) => _buildForm(brands, categories),
        ),
      ),
    );
  }
}
