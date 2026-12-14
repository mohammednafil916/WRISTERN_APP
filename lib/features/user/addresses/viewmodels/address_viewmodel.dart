import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wristern_app/features/user/addresses/models/address_model.dart';
import 'package:wristern_app/features/user/addresses/repositories/address_repository.dart';

final addressViewModelProvider =
    AsyncNotifierProvider<AddressViewModel, List<AddressModel>>(
      AddressViewModel.new,
    );

class AddressViewModel extends AsyncNotifier<List<AddressModel>> {
  final AddressRepository _addressRepository = AddressRepository();

  @override
  Future<List<AddressModel>> build() async {
    return _addressRepository.getAddresses();
  }

  Future<void> addAddress(AddressModel address) async {
    state = const AsyncLoading();

    state = await AsyncValue.guard(() async {
      final savedAddress = await _addressRepository.addAddress(address);

      final addresses = await _addressRepository.getAddresses();

      // Make the first address default automatically.
      // If the user selected default, make this address default.
      if (address.isDefault || addresses.length == 1) {
        await _addressRepository.setDefaultAddress(savedAddress.id);
      }

      return _addressRepository.getAddresses();
    });
  }

  Future<void> updateAddress(AddressModel address) async {
    state = const AsyncLoading();

    state = await AsyncValue.guard(() async {
      await _addressRepository.updateAddress(address);

      // If the edited address is selected as default,
      // remove the default status from all other addresses.
      if (address.isDefault) {
        await _addressRepository.setDefaultAddress(address.id);
      }

      return _addressRepository.getAddresses();
    });
  }

  Future<void> deleteAddress(String addressId) async {
    state = const AsyncLoading();

    state = await AsyncValue.guard(() async {
      await _addressRepository.deleteAddress(addressId);

      final addresses = await _addressRepository.getAddresses();

      // If addresses remain but none is default,
      // make the first remaining address the default.
      if (addresses.isNotEmpty &&
          !addresses.any((address) => address.isDefault)) {
        await _addressRepository.setDefaultAddress(addresses.first.id);
      }

      return _addressRepository.getAddresses();
    });
  }

  Future<void> setDefaultAddress(String addressId) async {
    state = const AsyncLoading();

    state = await AsyncValue.guard(() async {
      await _addressRepository.setDefaultAddress(addressId);
      return _addressRepository.getAddresses();
    });
  }

  Future<void> refreshAddresses() async {
    state = const AsyncLoading();

    state = await AsyncValue.guard(() => _addressRepository.getAddresses());
  }
}
