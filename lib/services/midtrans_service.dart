// Service untuk integrasi Midtrans sebagai payment gateway
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:convert' as convert show base64;

class MidtransService {
  // Midtrans credentials dari file .env
  static final String _serverKey = dotenv.env['MIDTRANS_SERVER_KEY'] ?? '';
  static final String _clientKey = dotenv.env['MIDTRANS_CLIENT_KEY'] ?? '';
  static final bool _isProduction = 
      dotenv.env['MIDTRANS_IS_PRODUCTION'] == 'true';

  // Base URL API Midtrans
  static final String _baseUrl = _isProduction
      ? 'https://app.midtrans.com/snap/v1'
      : 'https://app.sandbox.midtrans.com/snap/v1';

  // Fungsi untuk generate Snap Token dari Midtrans
  // order_id: ID pesanan unik
  // gross_amount: total harga yang perlu dibayar (dalam Rupiah)
  // customer_email: email customer
  // customer_name: nama customer
  // customer_phone: nomor telepon customer
  // items: list item yang dibeli [{'id': '1', 'price': 10000, 'quantity': 1, 'name': 'Produk A'}, ...]
  // Return: snapToken string untuk membuka payment page Midtrans
  Future<String> generateSnapToken({
    required String orderId,
    required int grossAmount,
    required String customerEmail,
    required String customerName,
    required String customerPhone,
    required List<Map<String, dynamic>> items,
  }) async {
    try {
      // Encode server key ke base64 untuk authorization
      final encoding = convert.base64.encode(utf8.encode('$_serverKey:'));

      final response = await http.post(
        Uri.parse('$_baseUrl/transactions'),
        headers: {
          'Authorization': 'Basic $encoding',
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({
          'transaction_details': {
            'order_id': orderId,
            'gross_amount': grossAmount,
          },
          'customer_details': {
            'email': customerEmail,
            'first_name': customerName,
            'phone': customerPhone,
          },
          'item_details': items,
          'callbacks': {
            'finish': 'tintaku://payment/finish',
            'error': 'tintaku://payment/error',
            'pending': 'tintaku://payment/pending',
          },
        }),
      );

      if (response.statusCode == 201) {
        final json = jsonDecode(response.body);
        final token = json['token'] as String;
        return token;
      } else {
        throw Exception('Gagal generate snap token: ${response.body}');
      }
    } catch (e) {
      throw Exception('Error generateSnapToken: $e');
    }
  }

  // Fungsi untuk mengecek status pembayaran dari Midtrans
  // order_id: ID pesanan yang ingin dicek statusnya
  // Return: map berisi status pembayaran {'status': 'capture', 'fraud_status': 'accept', ...}
  Future<Map<String, dynamic>> checkTransactionStatus(String orderId) async {
    try {
      final encoding = convert.base64.encode(utf8.encode('$_serverKey:'));

      final response = await http.get(
        Uri.parse('$_baseUrl/transactions/$orderId/status'),
        headers: {
          'Authorization': 'Basic $encoding',
          'Accept': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);
        return json as Map<String, dynamic>;
      } else {
        throw Exception('Gagal cek status: ${response.body}');
      }
    } catch (e) {
      throw Exception('Error checkTransactionStatus: $e');
    }
  }

  // Fungsi untuk cancel transaksi di Midtrans
  // order_id: ID pesanan yang ingin dibatalkan
  Future<void> cancelTransaction(String orderId) async {
    try {
      final encoding = convert.base64.encode(utf8.encode('$_serverKey:'));

      final response = await http.post(
        Uri.parse('$_baseUrl/transactions/$orderId/cancel'),
        headers: {
          'Authorization': 'Basic $encoding',
          'Accept': 'application/json',
        },
      );

      if (response.statusCode != 200) {
        throw Exception('Gagal cancel transaksi: ${response.body}');
      }
    } catch (e) {
      throw Exception('Error cancelTransaction: $e');
    }
  }

  // Fungsi untuk mendapatkan client key Midtrans
  // Digunakan di frontend untuk inisialisasi Midtrans SDK
  String getClientKey() => _clientKey;

  // Fungsi untuk check apakah setup production atau sandbox
  bool isProduction() => _isProduction;
}

// Enum untuk status pembayaran dari Midtrans
enum PaymentStatus {
  pending,     // Pembayaran belum dikonfirmasi
  capture,     // Pembayaran berhasil (untuk kredit kartu)
  settle,      // Pembayaran berhasil settle
  denied,      // Pembayaran ditolak
  expired,     // Pembayaran expired
  cancelled,   // Pembayaran dibatalkan
  failed,      // Pembayaran gagal
}

// Fungsi untuk convert string status dari Midtrans ke enum
PaymentStatus parsePaymentStatus(String status) {
  switch (status.toLowerCase()) {
    case 'pending':
      return PaymentStatus.pending;
    case 'capture':
      return PaymentStatus.capture;
    case 'settle':
      return PaymentStatus.settle;
    case 'denied':
      return PaymentStatus.denied;
    case 'expired':
      return PaymentStatus.expired;
    case 'cancelled':
      return PaymentStatus.cancelled;
    case 'failed':
      return PaymentStatus.failed;
    default:
      return PaymentStatus.pending;
  }
}