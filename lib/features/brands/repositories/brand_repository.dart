import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter/foundation.dart';

class BrandRepository {
  final SupabaseClient _supabase = Supabase.instance.client;

  // Fetch all brands from Supabase

  Future<List<Map<String, dynamic>>> getBrands() async {
    debugPrint('Fetching brands from Supabase...');

    final response = await _supabase.from('brands').select().order('name');

    debugPrint('Brands response: $response');

    return response;
  }

  Future<void> addBrand(String name) async {
    await _supabase.from('brands').insert({'name': name});
  }

  Future<void> updateBrand(String id, String newName) async {
    await _supabase.from('brands').update({'name': newName}).eq('id', id);
  }

  Future<bool> deleteBrand(String id) async {
    final response = await _supabase
        .from('brands')
        .delete()
        .eq('id', id)
        .select();

    return response.isNotEmpty;
  }
}
