import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wristern_app/features/user/cart/models/cart_item_model.dart';
import 'package:wristern_app/features/user/checkout/repositories/checkout_repository.dart';
import 'package:wristern_app/features/user/orders/viewmodels/order_viewmodel.dart';

final checkoutRepositoryProvider = Provider<CheckoutRepository>((ref) {
  return CheckoutRepository();
});

final checkoutViewModelProvider =
    AsyncNotifierProvider<CheckoutViewModel, void>(CheckoutViewModel.new);

class CheckoutViewModel extends AsyncNotifier<void> {
  late final CheckoutRepository _checkoutRepository;

  @override
  Future<void> build() async {
    _checkoutRepository = ref.read(checkoutRepositoryProvider);
  }

  Future<String> placeCodOrder({
    required String addressId,
    required List<CartItemModel> items,
  }) async {
    state = const AsyncLoading();

    try {
      final orderId = await _checkoutRepository.placeCodOrder(
        addressId: addressId,
        items: items,
      );

      // Refresh orders after successfully placing an order.
      ref.invalidate(orderViewModelProvider);

      state = const AsyncData(null);

      return orderId;
    } catch (error, stackTrace) {
      state = AsyncError(error, stackTrace);
      rethrow;
    }
  }
}
