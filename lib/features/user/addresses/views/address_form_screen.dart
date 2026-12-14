import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:wristern_app/core/constants/app_colors.dart';
import 'package:wristern_app/features/user/addresses/models/address_model.dart';
import 'package:wristern_app/features/user/addresses/viewmodels/address_viewmodel.dart';

class AddressFormScreen extends ConsumerStatefulWidget {
  final AddressModel? address;

  const AddressFormScreen({super.key, this.address});

  @override
  ConsumerState<AddressFormScreen> createState() => _AddressFormScreenState();
}

class _AddressFormScreenState extends ConsumerState<AddressFormScreen> {
  final _formKey = GlobalKey<FormState>();

  final _fullNameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressLine1Controller = TextEditingController();
  final _addressLine2Controller = TextEditingController();
  final _landmarkController = TextEditingController();
  final _cityController = TextEditingController();
  final _stateController = TextEditingController();
  final _postalCodeController = TextEditingController();
  final _countryController = TextEditingController();

  String _addressType = 'Home';
  bool _isDefault = false;
  bool _isSaving = false;

  String? _fullNameError;
  String? _phoneError;

  bool get _isEditing => widget.address != null;

  final RegExp _nameRegex = RegExp(r'^[a-zA-Z ]+$');
  final RegExp _digitsRegex = RegExp(r'^[0-9]+$');

  @override
  void initState() {
    super.initState();

    final address = widget.address;

    if (address != null) {
      _fullNameController.text = address.fullName;
      _phoneController.text = address.phone;
      _addressLine1Controller.text = address.addressLine1;
      _addressLine2Controller.text = address.addressLine2 ?? '';
      _landmarkController.text = address.landmark ?? '';
      _cityController.text = address.city;
      _stateController.text = address.state;
      _postalCodeController.text = address.postalCode;
      _countryController.text = address.country;
      _addressType = address.addressType;
      _isDefault = address.isDefault;
    } else {
      _countryController.text = 'India';
    }
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    _phoneController.dispose();
    _addressLine1Controller.dispose();
    _addressLine2Controller.dispose();
    _landmarkController.dispose();
    _cityController.dispose();
    _stateController.dispose();
    _postalCodeController.dispose();
    _countryController.dispose();

    super.dispose();
  }

  // Full Name, City, State and Country validation.
  String? _validateName(String? value, String fieldName) {
    final text = value?.trim() ?? '';

    if (text.isEmpty) {
      return 'Please enter $fieldName.';
    }

    if (!_nameRegex.hasMatch(text)) {
      return '$fieldName can contain only letters and spaces.';
    }

    return null;
  }

  // Mobile number validation.
  String? _validatePhone(String? value) {
    final phone = value?.trim() ?? '';

    if (phone.isEmpty) {
      return 'Please enter your mobile number.';
    }

    if (!_digitsRegex.hasMatch(phone)) {
      return 'Mobile number must contain digits only.';
    }

    if (phone.length != 10) {
      return 'Mobile number must be exactly 10 digits.';
    }

    return null;
  }

  // Address validation.
  String? _validateAddress(String? value) {
    final address = value?.trim() ?? '';

    if (address.isEmpty) {
      return 'Please enter your address.';
    }

    if (address.length < 5) {
      return 'Address must contain at least 5 characters.';
    }

    return null;
  }

  // Postal code validation.
  String? _validatePostalCode(String? value) {
    final postalCode = value?.trim() ?? '';

    if (postalCode.isEmpty) {
      return 'Please enter your postal code.';
    }

    if (!_digitsRegex.hasMatch(postalCode)) {
      return 'Postal code must contain digits only.';
    }

    if (postalCode.length != 6) {
      return 'Postal code must be exactly 6 digits.';
    }

    return null;
  }

  // Save address with independent Full Name and Phone validation.
  Future<void> _saveAddress() async {
    final fullName = _fullNameController.text.trim();
    final phone = _phoneController.text.trim();

    // Validate Full Name and Phone Number independently.
    final fullNameError = _validateName(fullName, 'your full name');
    final phoneError = _validatePhone(phone);

    setState(() {
      _fullNameError = fullNameError;
      _phoneError = phoneError;
    });

    // Stop saving if either field is invalid.
    if (fullNameError != null || phoneError != null) {
      return;
    }

    // Validate all remaining form fields.
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() => _isSaving = true);

    try {
      final userId = Supabase.instance.client.auth.currentUser?.id;

      if (userId == null) {
        throw Exception('Please log in to save your address.');
      }

      final now = DateTime.now();

      final address = AddressModel(
        id: widget.address?.id ?? '',
        userId: userId,
        fullName: fullName,
        phone: phone,
        addressLine1: _addressLine1Controller.text.trim(),
        addressLine2: _addressLine2Controller.text.trim().isEmpty
            ? null
            : _addressLine2Controller.text.trim(),
        landmark: _landmarkController.text.trim().isEmpty
            ? null
            : _landmarkController.text.trim(),
        city: _cityController.text.trim(),
        state: _stateController.text.trim(),
        postalCode: _postalCodeController.text.trim(),
        country: _countryController.text.trim(),
        addressType: _addressType,
        isDefault: _isDefault,
        createdAt: widget.address?.createdAt ?? now,
        updatedAt: now,
      );

      final viewModel = ref.read(addressViewModelProvider.notifier);

      if (_isEditing) {
        await viewModel.updateAddress(address);
      } else {
        await viewModel.addAddress(address);
      }

      if (!mounted) return;

      final currentState = ref.read(addressViewModelProvider);

      if (currentState.hasError) {
        throw currentState.error!;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isEditing
                ? 'Address updated successfully.'
                : 'Address added successfully.',
          ),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.pop(context);
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error.toString().replaceFirst('Exception: ', '')),
          backgroundColor: AppColors.error,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
    String? Function(String?)? validator,
    TextInputType keyboardType = TextInputType.text,
    List<TextInputFormatter>? inputFormatters,
    int maxLines = 1,
    bool required = true,
    String? errorText,
    ValueChanged<String>? onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          inputFormatters: inputFormatters,
          maxLines: maxLines,
          onChanged: onChanged,
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
            hintText: 'Enter $label',
            hintStyle: const TextStyle(color: Colors.white38),
            filled: true,
            fillColor: AppColors.surface,
            errorText: errorText,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide.none,
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 14,
            ),
          ),
          validator:
              validator ??
              (value) {
                if (required && (value == null || value.trim().isEmpty)) {
                  return 'Please enter $label.';
                }

                return null;
              },
        ),
        const SizedBox(height: 18),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_isEditing ? 'Edit Address' : 'Add Address')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Full Name
            _buildTextField(
              label: 'Full Name',
              controller: _fullNameController,
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z ]')),
              ],
              errorText: _fullNameError,
              validator: (_) => null,
              onChanged: (value) {
                setState(() {
                  _fullNameError = _validateName(value, 'your full name');
                });
              },
            ),

            // Mobile Number
            _buildTextField(
              label: 'Phone Number',
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(10),
              ],
              errorText: _phoneError,
              validator: (_) => null,
              onChanged: (value) {
                setState(() {
                  _phoneError = _validatePhone(value);
                });
              },
            ),

            // Address Line 1
            _buildTextField(
              label: 'Address Line 1',
              controller: _addressLine1Controller,
              validator: _validateAddress,
            ),

            // Address Line 2
            _buildTextField(
              label: 'Address Line 2 (Optional)',
              controller: _addressLine2Controller,
              required: false,
            ),

            // Landmark
            _buildTextField(
              label: 'Landmark (Optional)',
              controller: _landmarkController,
              required: false,
            ),

            // City
            _buildTextField(
              label: 'City',
              controller: _cityController,
              validator: (value) => _validateName(value, 'your city'),
            ),

            // State
            _buildTextField(
              label: 'State',
              controller: _stateController,
              validator: (value) => _validateName(value, 'your state'),
            ),

            // Postal Code
            _buildTextField(
              label: 'Postal Code',
              controller: _postalCodeController,
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(6),
              ],
              validator: _validatePostalCode,
            ),

            // Country
            _buildTextField(
              label: 'Country',
              controller: _countryController,
              validator: (value) => _validateName(value, 'your country'),
            ),

            const Text(
              'Address Type',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),

            DropdownButtonFormField<String>(
              initialValue: _addressType,
              dropdownColor: AppColors.surface,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                filled: true,
                fillColor: AppColors.surface,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide.none,
                ),
              ),
              items: ['Home', 'Work', 'Other'].map((type) {
                return DropdownMenuItem(value: type, child: Text(type));
              }).toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() => _addressType = value);
                }
              },
            ),

            const SizedBox(height: 12),

            CheckboxListTile(
              value: _isDefault,
              onChanged: (value) {
                setState(() => _isDefault = value ?? false);
              },
              title: const Text(
                'Set as default address',
                style: TextStyle(color: Colors.white),
              ),
              activeColor: AppColors.primary,
              checkColor: Colors.black,
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
            ),

            const SizedBox(height: 20),

            ElevatedButton(
              onPressed: _isSaving ? null : _saveAddress,
              child: _isSaving
                  ? const SizedBox(
                      height: 22,
                      width: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.black,
                      ),
                    )
                  : Text(_isEditing ? 'Update Address' : 'Save Address'),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
