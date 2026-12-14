import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:wristern_app/features/user/addresses/models/address_model.dart';

class AddressRepository {
  final SupabaseClient _supabase = Supabase.instance.client;

  Future<List<AddressModel>> getAddresses() async {
    final userId = _supabase.auth.currentUser?.id;

    if (userId == null) {
      throw Exception('User is not logged in.');
    }

    final response = await _supabase
        .from('user_addresses')
        .select()
        .eq('user_id', userId)
        .order('is_default', ascending: false)
        .order('created_at', ascending: false);

    return (response as List)
        .map((address) => AddressModel.fromMap(address))
        .toList();
  }

  Future<AddressModel> addAddress(AddressModel address) async {
    final response = await _supabase
        .from('user_addresses')
        .insert(address.toMap())
        .select()
        .single();

    return AddressModel.fromMap(response);
  }

  Future<AddressModel> updateAddress(AddressModel address) async {
    final userId = _supabase.auth.currentUser?.id;

    if (userId == null) {
      throw Exception('User is not logged in.');
    }

    final response = await _supabase
        .from('user_addresses')
        .update({
          ...address.toMap(),
          'updated_at': DateTime.now().toIso8601String(),
        })
        .eq('id', address.id)
        .eq('user_id', userId)
        .select()
        .single();

    return AddressModel.fromMap(response);
  }

  Future<void> deleteAddress(String addressId) async {
    final userId = _supabase.auth.currentUser?.id;

    if (userId == null) {
      throw Exception('User is not logged in.');
    }

    await _supabase
        .from('user_addresses')
        .delete()
        .eq('id', addressId)
        .eq('user_id', userId);
  }

  Future<void> setDefaultAddress(String addressId) async {
    await _supabase.rpc(
      'set_default_address',
      params: {'p_address_id': addressId},
    );
  }
}
