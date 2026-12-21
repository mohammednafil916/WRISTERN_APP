import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:wristern_app/core/constants/app_colors.dart';
import 'package:wristern_app/features/admin/products/viewmodels/admin_product_viewmodel.dart';
import 'package:wristern_app/features/admin/products/widgets/add_product_form_sections.dart';
import 'package:wristern_app/features/admin/products/widgets/product_image_picker.dart';
import 'package:wristern_app/features/shared/brands/viewmodels/brand_viewmodel.dart';
import 'package:wristern_app/features/shared/products/models/product_model.dart';
import 'package:wristern_app/features/user/catalog/viewmodels/category_viewmodel.dart';

class AddProductScreen extends ConsumerStatefulWidget {
  final ProductModel? product;

  const AddProductScreen({super.key, this.product});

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
  late List<String> _existingImageUrls;

  String? _selectedBrandId;
  String? _selectedCategoryId;

  bool _isSaving = false;

  bool get _isEditing => widget.product != null;

  @override
  void initState() {
    super.initState();

    final product = widget.product;

    _existingImageUrls = List<String>.from(product?.imageUrls ?? []);

    if (product != null) {
      _nameController.text = product.name;
      _referenceController.text = product.referenceNo;
      _descriptionController.text = product.description ?? '';
      _movementController.text = product.movementType ?? '';
      _diameterController.text = product.caseDiameterMm?.toString() ?? '';
      _waterResistanceController.text = product.waterResistance ?? '';
      _priceController.text = product.price.toString();
      _stockController.text = product.stockQty.toString();

      _selectedBrandId = product.brandId;
      _selectedCategoryId = product.categoryId;
    }
  }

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

    if (_existingImageUrls.isEmpty && _selectedImages.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please add at least one product image.')),
      );
      return;
    }
    setState(() => _isSaving = true);
    try {
      final viewModel = ref.read(adminProductViewModelProvider.notifier);

      // Upload only newly selected images.
      final uploadedImageUrls = _selectedImages.isEmpty
          ? <String>[]
          : await viewModel.uploadProductImages(_selectedImages);

      // Combine retained existing images with newly uploaded images.
      final finalImageUrls = [..._existingImageUrls, ...uploadedImageUrls];

      final diameterText = _diameterController.text.trim();

      if (_isEditing) {
        await viewModel.updateProduct(
          productId: widget.product!.id,
          brandId: _selectedBrandId!,
          categoryId: _selectedCategoryId!,
          name: _nameController.text.trim(),
          referenceNo: _referenceController.text.trim(),
          description: _optionalValue(_descriptionController),
          movementType: _optionalValue(_movementController),
          caseDiameterMm: diameterText.isEmpty
              ? null
              : double.parse(diameterText),
          waterResistance: _optionalValue(_waterResistanceController),
          price: double.parse(_priceController.text.trim()),
          stockQty: int.parse(_stockController.text.trim()),
          imageUrls: finalImageUrls,
        );
      } else {
        await viewModel.addProduct(
          brandId: _selectedBrandId!,
          categoryId: _selectedCategoryId!,
          name: _nameController.text.trim(),
          referenceNo: _referenceController.text.trim(),
          description: _optionalValue(_descriptionController),
          movementType: _optionalValue(_movementController),
          caseDiameterMm: diameterText.isEmpty
              ? null
              : double.parse(diameterText),
          waterResistance: _optionalValue(_waterResistanceController),
          price: double.parse(_priceController.text.trim()),
          stockQty: int.parse(_stockController.text.trim()),
          imageUrls: finalImageUrls,
        );
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isEditing
                ? 'Product updated successfully.'
                : 'Product added successfully.',
          ),
          backgroundColor: AppColors.success,
        ),
      );
      context.pop();
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isEditing
                ? 'Unable to update product: $error'
                : 'Unable to add product: $error',
          ),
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

  void _updateExistingImages(List<String> imageUrls) {
    _existingImageUrls = List<String>.from(imageUrls);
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
                    key: ValueKey(widget.product?.id ?? 'new'),
                    enabled: !_isSaving,
                    initialImageUrls: _existingImageUrls,
                    onChanged: _updateImages,
                    onExistingImagesChanged: _updateExistingImages,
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
            : Text(
                _isEditing ? 'Update Product' : 'Save Product',
                style: const TextStyle(fontWeight: FontWeight.bold),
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
        title: Text(_isEditing ? 'Edit Product' : 'Add Product'),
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

