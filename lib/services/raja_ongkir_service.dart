// Service untuk integrasi RajaOngkir API (menghitung biaya pengiriman)
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class RajaOngkirService {
  // API Key RajaOngkir dari file .env
  static final String _apiKey = dotenv.env['RAJAONGKIR_API_KEY'] ?? '';
  
  // Base URL API RajaOngkir
  static const String _baseUrl = 'https://api.rajaongkir.com/starter';
  
  // Model untuk menyimpan data kota
  static const String _apiEndpointCities = '$_baseUrl/city';
  static const String _apiEndpointCost = '$_baseUrl/cost';

  // Fungsi untuk mendapatkan daftar kota/kecamatan dari RajaOngkir
  // Return map dengan list kota: [{'city_id': '1', 'city_name': 'Jakarta', 'province_id': '1', ...}, ...]
  Future<List<Map<String, dynamic>>> getCities() async {
    try {
      final response = await http.get(
        Uri.parse(_apiEndpointCities),
        headers: {
          'key': _apiKey,
        },
      );

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);
        final results = json['rajaongkir']['results'] as List;
        return results.map((e) => e as Map<String, dynamic>).toList();
      } else {
        throw Exception('Gagal mengambil data kota: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error getCities: $e');
    }
  }

  // Fungsi untuk menghitung biaya pengiriman antar kota dengan kurir tertentu
  // origin: kota asal (city_id dari RajaOngkir)
  // destination: kota tujuan (city_id dari RajaOngkir)
  // weight: berat dalam gram
  // courier: kurir pilihan (jne, j&t, sicepat, etc)
  // Return list cost dengan detail harga per kurir: [{'service': 'OKE', 'description': 'OKE', 'cost': [{'value': 25000, 'etd': '1-2'}]}, ...]
  Future<List<Map<String, dynamic>>> getCost({
    required String origin,
    required String destination,
    required int weight,
    required String courier,
  }) async {
    try {
      final response = await http.post(
        Uri.parse(_apiEndpointCost),
        headers: {
          'key': _apiKey,
          'Content-Type': 'application/x-www-form-urlencoded',
        },
        body: {
          'origin': origin,
          'destination': destination,
          'weight': weight.toString(),
          'courier': courier,
        },
      );

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);
        final results = json['rajaongkir']['results'][0]['costs'] as List;
        return results.map((e) => e as Map<String, dynamic>).toList();
      } else {
        throw Exception('Gagal menghitung ongkir: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error getCost: $e');
    }
  }

  // Fungsi untuk mendapatkan estimasi waktu dan harga pengiriman
  // Memanggil getCost dan mengformat hasilnya menjadi format yang mudah ditampilkan
  Future<List<ShippingOption>> getShippingOptions({
    required String origin,
    required String destination,
    required int weight,
    required String courier,
  }) async {
    try {
      final costs = await getCost(
        origin: origin,
        destination: destination,
        weight: weight,
        courier: courier,
      );

      final options = <ShippingOption>[];
      
      for (var cost in costs) {
        final service = cost['service'] as String;
        final description = cost['description'] as String;
        final costDetails = cost['cost'] as List;

        if (costDetails.isNotEmpty) {
          final firstCost = costDetails[0] as Map<String, dynamic>;
          final price = firstCost['value'] as int;
          final etd = firstCost['etd'] as String;

          options.add(ShippingOption(
            service: service,
            description: description,
            price: price,
            etd: etd,
            courier: courier,
          ));
        }
      }

      return options;
    } catch (e) {
      throw Exception('Error getShippingOptions: $e');
    }
  }
}

// Model untuk menyimpan opsi pengiriman
class ShippingOption {
  final String service;
  final String description;
  final int price;
  final String etd;
  final String courier;

  ShippingOption({
    required this.service,
    required this.description,
    required this.price,
    required this.etd,
    required this.courier,
  });

  // Format harga ke Rupiah
  String get formattedPrice {
    return 'Rp ${price.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]},')}';
  }

  // Gabungkan semua info untuk ditampilkan
  String get displayText => '$description - $formattedPrice ($etd hari)';
}