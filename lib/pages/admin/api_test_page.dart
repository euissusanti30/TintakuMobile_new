// Halaman untuk menguji koneksi semua API (RajaOngkir, Midtrans, Supabase)
import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';

class ApiTestPage extends StatefulWidget {
  const ApiTestPage({super.key});

  @override
  State<ApiTestPage> createState() => _ApiTestPageState();
}

class _ApiTestPageState extends State<ApiTestPage> {
  // Map untuk menyimpan hasil test setiap API
  final Map<String, dynamic> _testResults = {
    'rajaongkir': {'status': 'waiting', 'message': 'Menunggu...'},
    'midtrans': {'status': 'waiting', 'message': 'Menunggu...'},
    'supabase': {'status': 'waiting', 'message': 'Menunggu...'},
  };

  @override
  void initState() {
    super.initState();
    // Jalankan semua test otomatis saat halaman dibuka
    _runAllTests();
  }

  // Fungsi utama untuk menjalankan semua test API secara bersamaan
  Future<void> _runAllTests() async {
    setState(() {
      _testResults['rajaongkir'] = {'status': 'loading', 'message': 'Menguji...'};
      _testResults['midtrans'] = {'status': 'loading', 'message': 'Menguji...'};
      _testResults['supabase'] = {'status': 'loading', 'message': 'Menguji...'};
    });

    // Jalankan ketiga test secara parallel
    await Future.wait([
      _testRajaOngkir(),
      _testMidtrans(),
      _testSupabase(),
    ]);
  }

  // Fungsi untuk test koneksi RajaOngkir API
  Future<void> _testRajaOngkir() async {
    try {
      final apiKey = dotenv.env['RAJAONGKIR_API_KEY'] ?? '';
      
      if (apiKey.isEmpty) {
        setState(() {
          _testResults['rajaongkir'] = {
            'status': 'error',
            'message': 'API Key kosong di .env'
          };
        });
        return;
      }

      final response = await http.get(
        Uri.parse('https://api.rajaongkir.com/starter/city'),
        headers: {'key': apiKey},
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);
        final results = json['rajaongkir']['results'] as List;
        setState(() {
          _testResults['rajaongkir'] = {
            'status': 'success',
            'message': 'Terhubung! Berhasil ambil ${results.length} kota'
          };
        });
      } else {
        setState(() {
          _testResults['rajaongkir'] = {
            'status': 'error',
            'message': 'Status ${response.statusCode}: Pastikan API Key benar'
          };
        });
      }
    } catch (e) {
      setState(() {
        _testResults['rajaongkir'] = {
          'status': 'error',
          'message': 'Error: $e'
        };
      });
    }
  }

  // Fungsi untuk test koneksi Midtrans API
  Future<void> _testMidtrans() async {
    try {
      final serverKey = dotenv.env['MIDTRANS_SERVER_KEY'] ?? '';
      
      if (serverKey.isEmpty) {
        setState(() {
          _testResults['midtrans'] = {
            'status': 'error',
            'message': 'Server Key kosong di .env'
          };
        });
        return;
      }

      final encoding = base64.encode(utf8.encode('$serverKey:'));
      
      final response = await http.get(
        Uri.parse('https://api.sandbox.midtrans.com/v2/ping'),
        headers: {
          'Authorization': 'Basic $encoding',
          'Accept': 'application/json',
        },
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 401) {
        setState(() {
          _testResults['midtrans'] = {
            'status': 'error',
            'message': 'Server Key tidak valid (401 Unauthorized)'
          };
        });
      } else {
        setState(() {
          _testResults['midtrans'] = {
            'status': 'success',
            'message': 'Server Key valid dan terhubung ke Midtrans (Sandbox)'
          };
        });
      }
    } catch (e) {
      setState(() {
        _testResults['midtrans'] = {
          'status': 'error',
          'message': 'Error: $e'
        };
      });
    }
  }

  // Fungsi untuk test koneksi Supabase Database
  Future<void> _testSupabase() async {
    try {
      final supabaseUrl = dotenv.env['SUPABASE_URL'] ?? '';
      final supabaseAnonKey = dotenv.env['SUPABASE_ANON_KEY'] ?? '';
      
      if (supabaseUrl.isEmpty || supabaseAnonKey.isEmpty) {
        setState(() {
          _testResults['supabase'] = {
            'status': 'error',
            'message': 'URL atau Anon Key kosong di .env'
          };
        });
        return;
      }

      final client = Supabase.instance.client;
      
      try {
        await client.from('products').select().limit(1);
        
        try {
          await client.from('customers').select().limit(1);
          setState(() {
            _testResults['supabase'] = {
              'status': 'success',
              'message': 'Terhubung! Tabel products & customers OK'
            };
          });
        } catch (e) {
          setState(() {
            _testResults['supabase'] = {
              'status': 'warning',
              'message': 'Tabel products OK, tapi customers belum dibuat.'
            };
          });
        }
      } catch (e) {
        setState(() {
          _testResults['supabase'] = {
            'status': 'error',
            'message': 'Gagal query database: $e'
          };
        });
      }
    } catch (e) {
      setState(() {
        _testResults['supabase'] = {
          'status': 'error',
          'message': 'Error: $e'
        };
      });
    }
  }

  Widget _getStatusIcon(String status) {
    switch (status) {
      case 'success':
        return const Icon(Icons.check_circle, color: Colors.green, size: 32);
      case 'error':
        return const Icon(Icons.error, color: Colors.red, size: 32);
      case 'warning':
        return const Icon(Icons.warning_amber, color: Colors.orange, size: 32);
      case 'loading':
        return const SizedBox(
          width: 32,
          height: 32,
          child: CircularProgressIndicator(strokeWidth: 2),
        );
      default:
        return const Icon(Icons.pending, color: Colors.grey, size: 32);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Test API Integration'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Status Koneksi API',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            _buildTestCard(
              title: 'RajaOngkir API',
              status: _testResults['rajaongkir']['status'],
              message: _testResults['rajaongkir']['message'],
            ),
            const SizedBox(height: 12),
            _buildTestCard(
              title: 'Midtrans Payment Gateway',
              status: _testResults['midtrans']['status'],
              message: _testResults['midtrans']['message'],
            ),
            const SizedBox(height: 12),
            _buildTestCard(
              title: 'Supabase Database',
              status: _testResults['supabase']['status'],
              message: _testResults['supabase']['message'],
            ),
            const SizedBox(height: 30),
            ElevatedButton.icon(
              onPressed: _runAllTests,
              icon: const Icon(Icons.refresh),
              label: const Text('Test Ulang'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTestCard({
    required String title,
    required String status,
    required String message,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            _getStatusIcon(status),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    message,
                    style: const TextStyle(fontSize: 13, color: Colors.grey),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
