import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/saved_address.dart';

abstract interface class AddressRepository {
  Future<List<SavedAddress>> getAddresses();

  Future<SavedAddress> saveAddress({
    String? id,
    required Map<String, String> fields,
  });

  Future<void> setDefaultAddress(String id);

  Future<void> deleteAddress(String id);
}

class SupabaseAddressRepository implements AddressRepository {
  SupabaseAddressRepository({SupabaseClient? client})
    : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;

  String get _userId {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) {
      throw StateError('Login diperlukan untuk mengakses alamat.');
    }
    return userId;
  }

  @override
  Future<List<SavedAddress>> getAddresses() async {
    final rows = await _client
        .from('customer_addresses')
        .select()
        .eq('user_id', _userId)
        .order('is_default', ascending: false)
        .order('created_at');
    return (rows as List)
        .map((row) => SavedAddress.fromJson(row as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<SavedAddress> saveAddress({
    String? id,
    required Map<String, String> fields,
  }) async {
    final userId = _userId;
    final values = _toDatabaseFields(fields);
    final Map<String, dynamic> row;

    if (id == null) {
      row = await _client
          .from('customer_addresses')
          .insert({'user_id': userId, ...values})
          .select()
          .single();
    } else {
      final updated = await _client
          .from('customer_addresses')
          .update(values)
          .eq('id', id)
          .eq('user_id', userId)
          .select()
          .maybeSingle();
      if (updated == null) {
        throw StateError('Alamat tidak ditemukan atau bukan milik akun ini.');
      }
      row = updated;
    }

    var addresses = await getAddresses();
    if (addresses.isNotEmpty &&
        !addresses.any((address) => address.isDefault)) {
      await setDefaultAddress(addresses.first.id);
      addresses = await getAddresses();
    }
    return addresses.firstWhere((address) => address.id == row['id']);
  }

  @override
  Future<void> setDefaultAddress(String id) async {
    await _client.rpc(
      'set_default_customer_address',
      params: {'p_address_id': id},
    );
  }

  @override
  Future<void> deleteAddress(String id) async {
    await _client.rpc('delete_customer_address', params: {'p_address_id': id});
  }

  Map<String, dynamic> _toDatabaseFields(Map<String, String> fields) => {
    'recipient_name': fields['nama']!.trim(),
    'phone': fields['phone']!.trim(),
    'detail': fields['detail']!.trim(),
    'village': _nullable(fields['kelurahan']),
    'district': _nullable(fields['kecamatan']),
    'regency': _nullable(fields['kabupaten']),
    'city': _nullable(fields['kota']),
  };

  String? _nullable(String? value) {
    final trimmed = value?.trim() ?? '';
    return trimmed.isEmpty ? null : trimmed;
  }
}
