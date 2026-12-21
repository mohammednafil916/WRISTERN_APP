import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:wristern_app/core/constants/app_colors.dart';
import 'package:wristern_app/features/shared/banners/models/banner_model.dart';
import 'package:wristern_app/features/admin/banners/viewmodels/admin_banner_form_view_model.dart';
import 'package:wristern_app/features/admin/banners/widgets/banner_image_picker.dart';

class AdminBannerFormScreen extends ConsumerStatefulWidget {
  final BannerModel? banner;

  const AdminBannerFormScreen({super.key, this.banner});

  @override
  ConsumerState<AdminBannerFormScreen> createState() =>
      _AdminBannerFormScreenState();
}

class _AdminBannerFormScreenState extends ConsumerState<AdminBannerFormScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _titleController;
  late final TextEditingController _subtitleController;
  late final TextEditingController _buttonTextController;
  late final TextEditingController _targetRouteController;
  late final TextEditingController _displayOrderController;

  XFile? _selectedImage;
  String? _existingImageUrl;
  bool _isActive = true;

  bool get _isEditing => widget.banner != null;

  @override
  void initState() {
    super.initState();

    final banner = widget.banner;

    _titleController = TextEditingController(text: banner?.title ?? '');
    _subtitleController = TextEditingController(text: banner?.subtitle ?? '');
    _buttonTextController = TextEditingController(
      text: banner?.buttonText ?? 'Shop Now',
    );
    _targetRouteController = TextEditingController(
      text: banner?.targetRoute ?? '',
    );
    _displayOrderController = TextEditingController(
      text: banner?.displayOrder.toString() ?? '0',
    );

    _existingImageUrl = banner?.imageUrl;
    _isActive = banner?.isActive ?? true;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _subtitleController.dispose();
    _buttonTextController.dispose();
    _targetRouteController.dispose();
    _displayOrderController.dispose();
    super.dispose();
  }

  Future<void> _saveBanner() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedImage == null &&
        (_existingImageUrl == null || _existingImageUrl!.isEmpty)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a banner image.')),
      );
      return;
    }

    try {
      await ref
          .read(adminBannerFormViewModelProvider.notifier)
          .saveBanner(
            bannerId: widget.banner?.id,
            title: _titleController.text,
            subtitle: _subtitleController.text,
            selectedImage: _selectedImage,
            existingImageUrl: _existingImageUrl,
            buttonText: _buttonTextController.text,
            targetRoute: _targetRouteController.text,
            displayOrder: int.tryParse(_displayOrderController.text) ?? 0,
            isActive: _isActive,
          );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isEditing
                ? 'Banner updated successfully.'
                : 'Banner added successfully.',
          ),
        ),
      );

      context.pop();
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Unable to save banner: $error')));
    }
  }

  InputDecoration _inputDecoration(String label) {
    return InputDecoration(
      labelText: label,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(
          color: AppColors.textSecondary.withValues(alpha: 0.25),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
    String? Function(String?)? validator,
    int maxLines = 1,
    TextInputType? keyboardType,
  }) {
    return TextFormField(
      controller: controller,
      decoration: _inputDecoration(label),
      validator: validator,
      maxLines: maxLines,
      keyboardType: keyboardType,
    );
  }

  @override
  Widget build(BuildContext context) {
    final formState = ref.watch(adminBannerFormViewModelProvider);
    final isSaving = formState.isLoading;

    return Scaffold(
      appBar: AppBar(title: Text(_isEditing ? 'Edit Banner' : 'Add Banner')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 750),
            child: Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  _buildTextField(
                    label: 'Banner Title',
                    controller: _titleController,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Please enter a banner title.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  _buildTextField(
                    label: 'Subtitle',
                    controller: _subtitleController,
                    maxLines: 2,
                  ),
                  const SizedBox(height: 20),
                  BannerImagePicker(
                    initialImageUrl: _existingImageUrl,
                    enabled: !isSaving,
                    onChanged: (image) {
                      _selectedImage = image;

                      if (image != null) {
                        _existingImageUrl = null;
                      }
                    },
                  ),
                  const SizedBox(height: 20),
                  _buildTextField(
                    label: 'Button Text',
                    controller: _buttonTextController,
                  ),
                  const SizedBox(height: 16),
                  _buildTextField(
                    label: 'Target Route',
                    controller: _targetRouteController,
                  ),
                  const SizedBox(height: 16),
                  _buildTextField(
                    label: 'Display Order',
                    controller: _displayOrderController,
                    keyboardType: TextInputType.number,
                    validator: (value) {
                      if (value == null || int.tryParse(value.trim()) == null) {
                        return 'Enter a valid display order.';
                      }
                      if (int.parse(value.trim()) < 0) {
                        return 'Display order cannot be negative.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Active Banner'),
                    subtitle: const Text(
                      'Only active banners appear on the home screen.',
                    ),
                    value: _isActive,
                    onChanged: isSaving
                        ? null
                        : (value) {
                            setState(() => _isActive = value);
                          },
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    height: 50,
                    child: ElevatedButton(
                      onPressed: isSaving ? null : _saveBanner,
                      child: isSaving
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Text(_isEditing ? 'Update Banner' : 'Save Banner'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
