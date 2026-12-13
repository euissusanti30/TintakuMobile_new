// Provider untuk mengelola data user dari tabel Supabase 'users'.
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class UserData {
  // Model data user dengan role (admin/customer)
  final String id;
  final String nama;
  final String email;
  final String? alamat;
  final String? noTelp;
  final String role; // 'admin' atau 'customer'
  
  UserData({
    required this.id,
    required this.nama,
    required this.email,
    this.alamat,
    this.noTelp,
    required this.role,
  });
  
  // Factory untuk parse JSON dari Supabase
  factory UserData.fromJson(Map<String, dynamic> json) {
    return UserData(
      id: json['id'] ?? '',
      nama: json['nama'] ?? '',
      email: json['email'] ?? '',
      alamat: json['alamat'],
      noTelp: json['no_telp'],
      role: json['role'] ?? 'customer',
    );
  }
  
  // Convert ke JSON untuk insert/update
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nama': nama,
      'email': email,
      'alamat': alamat,
      'no_telp': noTelp,
      'role': role,
    };
  }
  
  // Check apakah user adalah admin
  bool get isAdmin => role == 'admin';
  
  // Check apakah user adalah customer
  bool get isCustomer => role == 'customer';
}

// Alias untuk backward compatibility
typedef CustomerData = UserData;

class CustomerProvider extends ChangeNotifier {
  // Instance Supabase client
  final _supabase = Supabase.instance.client;
  
  // State
  CustomerData? _customer;
  bool _isLoading = false;
  String? _errorMessage;
  
  // Getter
  CustomerData? get customer => _customer;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get customerName => _customer?.nama;
  String? get customerEmail => _customer?.email;
  String? get customerAlamat => _customer?.alamat;
  String? get customerNoTelp => _customer?.noTelp;
  
  /// Fetch data user dari Supabase berdasarkan id
  Future<bool> fetchCustomer(String authId) async {
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();
      
      final response = await _supabase
          .from('users')
          .select()
          .eq('id', authId)
          .single();
      
      _customer = UserData.fromJson(response);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }
  
  /// Update profil user (nama, alamat, no_telp)
  Future<bool> updateProfile({
    required String nama,
    String? alamat,
    String? noTelp,
  }) async {
    if (_customer == null) return false;
    
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();
      
      await _supabase
          .from('users')
          .update({
            'nama': nama,
            'alamat': alamat,
            'no_telp': noTelp,
          })
          .eq('id', _customer!.id);
      
      // Update local state
      _customer = UserData(
        id: _customer!.id,
        nama: nama,
        email: _customer!.email,
        alamat: alamat,
        noTelp: noTelp,
        role: _customer!.role,
      );
      
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }
  
  /// Update alamat user
  Future<bool> updateAlamat(String alamat) async {
    if (_customer == null) return false;
    
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();
      
      await _supabase
          .from('users')
          .update({'alamat': alamat})
          .eq('id', _customer!.id);
      
      _customer = UserData(
        id: _customer!.id,
        nama: _customer!.nama,
        email: _customer!.email,
        alamat: alamat,
        noTelp: _customer!.noTelp,
        role: _customer!.role,
      );
      
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }
  
  /// Clear data user saat logout
  void clearCustomer() {
    _customer = null;
    _errorMessage = null;
    _isLoading = false;
    notifyListeners();
  }
}
