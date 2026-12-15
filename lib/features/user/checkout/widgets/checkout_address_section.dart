import 'package:material_ui/material_ui.dart';
import 'package:wristern_app/core/constants/app_colors.dart';
import 'package:wristern_app/features/user/addresses/models/address_model.dart';

class CheckoutAddressSection extends StatelessWidget {
  final List<AddressModel> addresses;
  final String? selectedAddressId;
  final ValueChanged<String> onAddressSelected;
  final VoidCallback onAddAddress;

  const CheckoutAddressSection({
    super.key,
    required this.addresses,
    required this.selectedAddressId,
    required this.onAddressSelected,
    required this.onAddAddress,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Delivery Address',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),

        if (addresses.isEmpty)
          _buildEmptyAddress()
        else
          ...addresses.map(_buildAddressCard),

        const SizedBox(height: 12),

        OutlinedButton.icon(
          onPressed: onAddAddress,
          icon: const Icon(Icons.add),
          label: const Text('Add New Address'),
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.primary,
            side: const BorderSide(color: AppColors.primary),
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyAddress() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Text(
        'No delivery address found. Please add an address to continue.',
        style: TextStyle(color: AppColors.textSecondary),
      ),
    );
  }

  Widget _buildAddressCard(AddressModel address) {
    final isSelected = selectedAddressId == address.id;

    return GestureDetector(
      onTap: () => onAddressSelected(address.id),
      child: Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? AppColors.primary : Colors.transparent,
            width: 1.5,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              isSelected ? Icons.radio_button_checked : Icons.radio_button_off,
              color: isSelected ? AppColors.primary : AppColors.textSecondary,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          address.fullName,
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      if (address.isDefault)
                        const Text(
                          'DEFAULT',
                          style: TextStyle(
                            color: AppColors.primary,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    [
                          address.addressLine1,
                          address.addressLine2,
                          address.landmark,
                          address.city,
                          address.state,
                          address.postalCode,
                          address.country,
                        ]
                        .where((part) => part != null && part.trim().isNotEmpty)
                        .join(', '),
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 13,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    address.phone,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
