import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wristern_app/core/constants/app_colors.dart';
import 'package:wristern_app/features/user/addresses/viewmodels/address_viewmodel.dart';
import 'package:wristern_app/features/user/cart/viewmodels/cart_viewmodel.dart';
import 'package:wristern_app/features/user/checkout/viewmodels/checkout_viewmodel.dart';
import 'package:wristern_app/features/user/checkout/widgets/checkout_address_section.dart';
import 'package:wristern_app/features/user/checkout/widgets/checkout_order_summary.dart';
import 'package:wristern_app/features/user/checkout/widgets/checkout_payment_section.dart';

class CheckoutScreen extends ConsumerStatefulWidget {
  const CheckoutScreen({super.key});

  @override
  ConsumerState<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends ConsumerState<CheckoutScreen> {
  String? _selectedAddressId;
  bool _isPlacingOrder = false;

  Future<void> _placeOrder() async {
    if (_isPlacingOrder) return;

    final selectedAddressId = _selectedAddressId;
    final cartItems = ref.read(cartViewModelProvider);

    if (selectedAddressId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please add and select a delivery address.'),
        ),
      );
      return;
    }

    if (cartItems.isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Your cart is empty.')));
      return;
    }

    setState(() {
      _isPlacingOrder = true;
    });

    try {
      final orderId = await ref
          .read(checkoutViewModelProvider.notifier)
          .placeCodOrder(addressId: selectedAddressId, items: cartItems);

      // Clear the cart only after successful order creation.
      await ref.read(cartViewModelProvider.notifier).clearCart();

      if (!mounted) return;

      await showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) {
          return AlertDialog(
            backgroundColor: AppColors.surface,
            title: const Text(
              'Order Placed Successfully!',
              style: TextStyle(color: AppColors.primary),
            ),
            content: Text(
              'Your COD order has been placed.\n\nOrder ID:\n$orderId',
              style: const TextStyle(color: AppColors.textPrimary),
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(dialogContext);
                  context.go('/home');
                },
                child: const Text(
                  'Continue Shopping',
                  style: TextStyle(color: AppColors.primary),
                ),
              ),
            ],
          );
        },
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Unable to place order: $error'),
          backgroundColor: AppColors.error,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isPlacingOrder = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final addressState = ref.watch(addressViewModelProvider);
    final cartItems = ref.watch(cartViewModelProvider);
    final cartViewModel = ref.read(cartViewModelProvider.notifier);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.textPrimary,
        title: const Text(
          'Checkout',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: cartItems.isEmpty
          ? const Center(
              child: Text(
                'Your cart is empty.',
                style: TextStyle(color: AppColors.textSecondary),
              ),
            )
          : addressState.when(
              loading: () => const Center(
                child: CircularProgressIndicator(color: AppColors.primary),
              ),
              error: (error, stackTrace) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Text(
                    'Unable to load addresses: $error',
                    style: const TextStyle(color: AppColors.error),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
              data: (addresses) {
                if (_selectedAddressId == null && addresses.isNotEmpty) {
                  final defaultAddress = addresses.firstWhere(
                    (address) => address.isDefault,
                    orElse: () => addresses.first,
                  );

                  _selectedAddressId = defaultAddress.id;
                }

                if (_selectedAddressId != null &&
                    !addresses.any(
                      (address) => address.id == _selectedAddressId,
                    )) {
                  _selectedAddressId = addresses.isNotEmpty
                      ? addresses.first.id
                      : null;
                }

                return Column(
                  children: [
                    Expanded(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            CheckoutAddressSection(
                              addresses: addresses,
                              selectedAddressId: _selectedAddressId,
                              onAddressSelected: (addressId) {
                                setState(() {
                                  _selectedAddressId = addressId;
                                });
                              },
                              onAddAddress: () async {
                                final wasAdded = await context.push<bool>(
                                  '/address-form',
                                );

                                if (!context.mounted) return;

                                if (wasAdded == true) {
                                  await ref
                                      .read(addressViewModelProvider.notifier)
                                      .refreshAddresses();

                                  if (!context.mounted) return;

                                  final updatedAddresses =
                                      ref
                                          .read(addressViewModelProvider)
                                          .value ??
                                      [];

                                  if (updatedAddresses.isNotEmpty) {
                                    final newestAddress = updatedAddresses
                                        .reduce((current, next) {
                                          return next.createdAt.isAfter(
                                                current.createdAt,
                                              )
                                              ? next
                                              : current;
                                        });

                                    setState(() {
                                      _selectedAddressId = newestAddress.id;
                                    });
                                  }
                                }
                              },
                            ),

                            const SizedBox(height: 28),

                            const CheckoutPaymentSection(),

                            const SizedBox(height: 28),

                            const Text(
                              'Your Items',
                              style: TextStyle(
                                color: AppColors.textPrimary,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),

                            const SizedBox(height: 12),

                            ...cartItems.map(
                              (item) => Container(
                                margin: const EdgeInsets.only(bottom: 10),
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: AppColors.surface,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        '${item.brandName ?? ''} ${item.name}',
                                        style: const TextStyle(
                                          color: AppColors.textPrimary,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ),
                                    Text(
                                      '${item.quantity} × ₹${item.price.toStringAsFixed(2)}',
                                      style: const TextStyle(
                                        color: AppColors.textSecondary,
                                        fontSize: 13,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    CheckoutOrderSummary(
                      totalItems: cartViewModel.totalItems,
                      subtotal: cartViewModel.totalPrice,
                      isLoading: _isPlacingOrder,
                      onPlaceOrder: _placeOrder,
                    ),
                  ],
                );
              },
            ),
    );
  }
}
