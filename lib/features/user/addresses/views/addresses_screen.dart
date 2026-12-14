import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wristern_app/core/constants/app_colors.dart';
import 'package:wristern_app/features/user/addresses/models/address_model.dart';
import 'package:wristern_app/features/user/addresses/viewmodels/address_viewmodel.dart';
import 'package:wristern_app/features/user/addresses/views/address_form_screen.dart';
import 'package:wristern_app/features/user/addresses/widgets/address_card.dart';
import 'package:wristern_app/features/user/addresses/widgets/empty_addresses.dart';

class AddressesScreen extends ConsumerStatefulWidget {
  const AddressesScreen({super.key});

  @override
  ConsumerState<AddressesScreen> createState() => _AddressesScreenState();
}

class _AddressesScreenState extends ConsumerState<AddressesScreen> {
  Future<void> _openAddressForm({AddressModel? address}) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddressFormScreen(address: address),
      ),
    );
  }

  Future<bool> _confirmDelete() async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: AppColors.surface,
          title: const Text(
            'Delete Address',
            style: TextStyle(color: Colors.white),
          ),
          content: const Text(
            'Are you sure you want to delete this address?',
            style: TextStyle(color: Colors.white70),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text(
                'Cancel',
                style: TextStyle(color: Colors.white70),
              ),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text(
                'Delete',
                style: TextStyle(color: AppColors.error),
              ),
            ),
          ],
        );
      },
    );

    return result ?? false;
  }

  void _showMessage(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? AppColors.error : Colors.green,
      ),
    );
  }

  Future<void> _deleteAddress(String addressId) async {
    final confirmed = await _confirmDelete();

    if (!confirmed || !mounted) return;

    await ref.read(addressViewModelProvider.notifier).deleteAddress(addressId);

    if (!mounted) return;

    final currentState = ref.read(addressViewModelProvider);

    if (currentState.hasError) {
      _showMessage(
        currentState.error.toString().replaceFirst('Exception: ', ''),
        isError: true,
      );
    } else {
      _showMessage('Address deleted successfully.');
    }
  }

  Future<void> _setDefaultAddress(String addressId) async {
    await ref
        .read(addressViewModelProvider.notifier)
        .setDefaultAddress(addressId);

    if (!mounted) return;

    final currentState = ref.read(addressViewModelProvider);

    if (currentState.hasError) {
      _showMessage(
        currentState.error.toString().replaceFirst('Exception: ', ''),
        isError: true,
      );
    } else {
      _showMessage('Default address updated successfully.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final addressState = ref.watch(addressViewModelProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('My Addresses')),

      body: addressState.when(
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
                  color: AppColors.error,
                  size: 48,
                ),
                const SizedBox(height: 12),
                Text(
                  error.toString().replaceFirst('Exception: ', ''),
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white70),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () {
                    ref
                        .read(addressViewModelProvider.notifier)
                        .refreshAddresses();
                  },
                  child: const Text('Try Again'),
                ),
              ],
            ),
          ),
        ),
        data: (addresses) {
          if (addresses.isEmpty) {
            return EmptyAddresses(onAddAddress: () => _openAddressForm());
          }

          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
            itemCount: addresses.length,
            separatorBuilder: (context, index) => const SizedBox(height: 16),
            itemBuilder: (context, index) {
              final address = addresses[index];

              return AddressCard(
                address: address,
                onEdit: () => _openAddressForm(address: address),
                onDelete: () => _deleteAddress(address.id),
                onSetDefault: () => _setDefaultAddress(address.id),
              );
            },
          );
        },
      ),

      // Show FAB only when saved addresses exist.
      floatingActionButton: addressState.maybeWhen(
        data: (addresses) {
          if (addresses.isEmpty) return null;

          return FloatingActionButton.extended(
            onPressed: () => _openAddressForm(),
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.black,
            icon: const Icon(Icons.add),
            label: const Text('Add Address'),
          );
        },
        orElse: () => null,
      ),
    );
  }
}
