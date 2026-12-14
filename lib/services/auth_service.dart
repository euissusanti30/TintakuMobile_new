// Autentikasi admin menggunakan Supabase Auth dan role pada tabel users.
import 'package:supabase_flutter/supabase_flutter.dart';

class AuthService {
  SupabaseClient get _supabase => Supabase.instance.client;

  Future<bool> login(String email, String password) async {
    try {
      final response = await _supabase.auth.signInWithPassword(
        email: email,
        password: password,
      );
      final user = response.user;
      if (user == null) return false;

      final profile = await _supabase
          .from('users')
          .select('role')
          .eq('id', user.id)
          .maybeSingle();
      if (profile?['role'] == 'admin') return true;

      await _supabase.auth.signOut();
      return false;
    } on AuthException {
      return false;
    } catch (_) {
      await _supabase.auth.signOut();
      rethrow;
    }
  }

  Future<void> logout() => _supabase.auth.signOut();

  Future<bool> isLoggedIn() async {
    final user = _supabase.auth.currentUser;
    if (user == null) return false;
    final profile = await _supabase
        .from('users')
        .select('role')
        .eq('id', user.id)
        .maybeSingle();
    return profile?['role'] == 'admin';
  }
}
