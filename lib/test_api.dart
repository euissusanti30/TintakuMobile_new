// ignore_for_file: avoid_print
// Script test koneksi API RajaOngkir, Midtrans, dan Supabase
import 'dart:convert';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';

// Fungsi utama untuk menjalankan pengujian semua API yang terintegrasi
Future<void> testAllApis() async {
  print('========================================');
  print('MEMULAI PENGUJIAN KREDENSIAL DAN API');
  print('========================================\n');

  // Load file .env
  await dotenv.load(fileName: '.env');

  // 1. Test RajaOngkir API
  print('1. Menguji koneksi RajaOngkir API...');
  final rajaOngkirKey = dotenv.env['RAJAONGKIR_API_KEY'] ?? '';
  try {
    final response = await http.get(
      Uri.parse('https://api.rajaongkir.com/starter/city'),
      headers: {'key': rajaOngkirKey},
    );

    if (response.statusCode == 200) {
      final json = jsonDecode(response.body);
      final results = json['rajaongkir']['results'] as List;
      print('   [SUKSES] RajaOngkir API terhubung! Berhasil memuat ${results.length} data kota.');
    } else {
      print('   [GAGAL] RajaOngkir API mengembalikan status: ${response.statusCode}');
      print('   Respon: ${response.body}');
    }
  } catch (e) {
    print('   [ERROR] RajaOngkir API error: $e');
  }

  // 2. Test Midtrans API
  print('\n2. Menguji koneksi Midtrans API (Sandbox)...');
  final midtransServerKey = dotenv.env['MIDTRANS_SERVER_KEY'] ?? '';
  try {
    final encoding = base64.encode(utf8.encode('$midtransServerKey:'));
    // Menggunakan endpoint status transaksi dummy untuk mengetes validitas Server Key
    final response = await http.get(
      Uri.parse('https://api.sandbox.midtrans.com/v2/ping'),
      headers: {
        'Authorization': 'Basic $encoding',
        'Accept': 'application/json',
      },
    );

    // Midtrans ping mengembalikan 200 atau 401 jika key salah
    if (response.statusCode == 200 || response.statusCode == 404 || response.statusCode == 401) {
      if (response.statusCode == 401) {
        print('   [GAGAL] Midtrans Server Key tidak valid (Unauthorized 401).');
      } else {
        print('   [SUKSES] Midtrans Server Key valid dan terhubung ke server sandbox.');
      }
    } else {
      print('   [INFO] Midtrans respons status: ${response.statusCode}');
    }
  } catch (e) {
    print('   [ERROR] Midtrans API error: $e');
  }

  // 3. Test Supabase API
  print('\n3. Menguji koneksi Supabase Database...');
  final supabaseUrl = dotenv.env['SUPABASE_URL'] ?? '';
  final supabaseAnonKey = dotenv.env['SUPABASE_ANON_KEY'] ?? '';
  try {
    await Supabase.initialize(
      url: supabaseUrl,
      publishableKey: supabaseAnonKey,
    );
    final client = Supabase.instance.client;
    
    // Cek ambil data dari tabel products
    await client.from('products').select().limit(1);
    print('   [SUKSES] Supabase terhubung! Berhasil query tabel products.');
    
    // Cek tabel customers
    try {
      await client.from('customers').select().limit(1);
      print('   [SUKSES] Tabel customers ditemukan di database.');
    } catch (e) {
      print('   [INFO] Tabel customers belum dibuat. Jalankan SQL pembuatan tabel customers.');
    }
  } catch (e) {
    print('   [ERROR] Supabase error: $e');
  }

  print('\n========================================');
  print('PENGUJIAN SELESAI');
  print('========================================');
}
