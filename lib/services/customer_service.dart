// Service untuk mengelola autentikasi dan data user (admin/customer)
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class CustomerService {
  // Register user baru dengan role default 'customer'
  Future<void> registerCustomer({
    required String email,
    required String password,
    required String nama,
    required String alamat,
    required String noTelp,
  }) async {
    try {
      // Langkah 1: Daftarkan user di Supabase Auth dengan metadata
      final authResponse = await Supabase.instance.client.auth.signUp(
        email: email,
        password: password,
        data: {
          'nama': nama,
          'alamat': alamat,
          'no_telp': noTelp,
          'role': 'customer',
        },
      );

      // Periksa apakah registrasi berhasil
      if (authResponse.user == null) {
        throw Exception("Gagal membuat akun. Coba lagi nanti.");
      }

      // Langkah 2: Login otomatis setelah register
      await Supabase.instance.client.auth.signInWithPassword(
        email: email,
        password: password,
      );
    } on AuthException catch (e) {
      throw Exception(e.message);
    } catch (e) {
      throw Exception("Error: $e");
    }
  }

  // Simpan data profil ke tabel users
  Future<void> createUserRecord({
    required String authId,
    required String email,
    required String nama,
    required String alamat,
    required String noTelp,
    String role = 'customer',
  }) async {
    try {
      final userData = {
        'id': authId,
        'email': email,
        'nama': nama,
        'alamat': alamat,
        'no_telp': noTelp,
        'role': role,
      };

      // Trigger Supabase mungkin sudah membuat row users saat Auth signup.
      // Upsert cegah duplicate primary key dan lengkapi data profil.
      await Supabase.instance.client
          .from('users')
          .upsert(userData, onConflict: 'id');
    } catch (e) {
      throw Exception("Gagal menyimpan profil: $e");
    }
  }

  // Login user dengan email dan password
  Future<void> loginCustomer({
    required String email,
    required String password,
  }) async {
    try {
      final response = await Supabase.instance.client.auth.signInWithPassword(
        email: email,
        password: password,
      );

      if (response.user == null) {
        throw Exception("Email atau password salah");
      }
    } on AuthException catch (e) {
      throw Exception(e.message);
    } catch (e) {
      throw Exception("Error: $e");
    }
  }

  // Logout user
  Future<void> logoutCustomer() async {
    try {
      await Supabase.instance.client.auth.signOut();
    } catch (e) {
      if (kDebugMode) {
        print("Error logout: $e");
      }
    }
  }

  // Ambil data user yang sedang login (return Map atau null)
  Future<Map<String, dynamic>?> getUserProfile() async {
    final session = Supabase.instance.client.auth.currentSession;
    if (session == null) return null;

    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) return null;

    try {
      final response = await Supabase.instance.client
          .from('users')
          .select()
          .eq('id', user.id)
          .single();

      return response;
    } catch (e) {
      return null;
    }
  }

  // Ambil data user lengkap dengan role untuk redirect setelah login
  Future<UserProfile?> getUserProfileWithRole() async {
    final data = await getUserProfile();
    if (data == null) return null;

    return UserProfile.fromJson(data);
  }

  // Getter untuk kompatibilitas backward
  Future<Map<String, dynamic>?> getCustomerProfile() async => getUserProfile();

  // Ambil semua pesanan untuk user yang sedang login
  Future<List<dynamic>> getCustomerOrders() async {
    final session = Supabase.instance.client.auth.currentSession;
    if (session == null) return [];

    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) return [];

    try {
      final orders = await Supabase.instance.client
          .from('orders')
          .select('*, order_items (*, products (name))')
          .eq('customer_id', user.id)
          .order('created_at', ascending: false);

      return orders;
    } catch (e) {
      return [];
    }
  }

  // Update status pembayaran pesanan
  Future<void> updatePaymentStatus(String orderId, String status) async {
    try {
      await Supabase.instance.client
          .from('orders')
          .update({'payment_status': status})
          .eq('id', orderId);
    } catch (e) {
      throw Exception("Gagal update status pembayaran: $e");
    }
  }

  // Update status pengiriman pesanan
  Future<void> updateOrderStatus(String orderId, String status) async {
    try {
      await Supabase.instance.client
          .from('orders')
          .update({'order_status': status})
          .eq('id', orderId);
    } catch (e) {
      throw Exception("Gagal update status pengiriman: $e");
    }
  }
}

// Helper class untuk profile dengan role
class UserProfile {
  final String id;
  final String email;
  final String nama;
  final String? alamat;
  final String? noTelp;
  final String role;

  UserProfile({
    required this.id,
    required this.email,
    required this.nama,
    this.alamat,
    this.noTelp,
    required this.role,
  });

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      id: json['id'] ?? '',
      email: json['email'] ?? '',
      nama: json['nama'] ?? '',
      alamat: json['alamat'],
      noTelp: json['no_telp'],
      role: json['role'] ?? 'customer',
    );
  }

  bool get isAdmin => role == 'admin';
  bool get isCustomer => role == 'customer';
}
