// Service untuk operasi CRUD produk ke Supabase
import 'dart:io';
import 'dart:typed_data';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/product_model.dart';

class SupabaseService {
  // Singleton pattern untuk Supabase client
  static final SupabaseClient _supabase = Supabase.instance.client;
  
  // Nama tabel di Supabase
  static const String _productsTable = 'products';
  
  // Nama bucket storage untuk foto produk
  static const String _storageBucket = 'product-images';

  // Fungsi untuk mengambil semua produk dari database
  // Return list of Product
  Future<List<Product>> getAllProducts() async {
    try {
      final response = await _supabase
          .from(_productsTable)
          .select()
          .order('created_at', ascending: false);
      
      return (response as List)
          .map((json) => Product.fromJson(json))
          .toList();
    } catch (e) {
      throw Exception('Gagal mengambil data produk: $e');
    }
  }

  // Fungsi untuk mengambil produk berdasarkan kategori
  // Return list of Product dengan kategori tertentu
  Future<List<Product>> getProductsByCategory(String category) async {
    try {
      final response = await _supabase
          .from(_productsTable)
          .select()
          .eq('category', category)
          .order('created_at', ascending: false);
      
      return (response as List)
          .map((json) => Product.fromJson(json))
          .toList();
    } catch (e) {
      throw Exception('Gagal mengambil produk berdasarkan kategori: $e');
    }
  }

  // Fungsi untuk upload foto produk ke Supabase Storage
  // Return URL foto yang sudah diupload
  Future<String> uploadProductImage(File imageFile, String fileName) async {
    return uploadProductImageBytes(await imageFile.readAsBytes(), fileName);
  }

  Future<String> uploadProductImageBytes(Uint8List bytes, String fileName) async {
    try {
      final String uniqueFileName = '${DateTime.now().millisecondsSinceEpoch}_$fileName';
      await _supabase.storage
          .from(_storageBucket)
          .uploadBinary(uniqueFileName, bytes);
      
      // Dapatkan public URL dari file yang diupload
      final String publicUrl = _supabase.storage
          .from(_storageBucket)
          .getPublicUrl(uniqueFileName);
      
      return publicUrl;
    } catch (e) {
      throw Exception('Gagal upload foto: $e');
    }
  }

  // Fungsi untuk menambah produk baru ke database
  // Return Product yang baru ditambahkan
  Future<Product> addProduct(Product product) async {
    try {
      final response = await _supabase
          .from(_productsTable)
          .insert(product.toJson())
          .select()
          .single();
      
      return Product.fromJson(response);
    } catch (e) {
      throw Exception('Gagal menambah produk: $e');
    }
  }

  // Fungsi untuk update produk yang sudah ada
  // Return Product yang sudah diupdate
  Future<Product> updateProduct(String id, Product product) async {
    try {
      final response = await _supabase
          .from(_productsTable)
          .update(product.toJson())
          .eq('id', id)
          .select()
          .single();
      
      return Product.fromJson(response);
    } catch (e) {
      throw Exception('Gagal update produk: $e');
    }
  }

  // Fungsi untuk hapus produk dari database
  // Juga hapus foto dari storage jika ada
  Future<void> deleteProduct(String id, String? imageUrl) async {
    try {
      // Hapus foto dari storage jika ada
      if (imageUrl != null && imageUrl.isNotEmpty) {
        // Extract filename dari URL
        final uri = Uri.parse(imageUrl);
        final fileName = uri.pathSegments.last;
        
        await _supabase.storage
            .from(_storageBucket)
            .remove([fileName]);
      }
      
      // Hapus data produk dari database
      await _supabase
          .from(_productsTable)
          .delete()
          .eq('id', id);
    } catch (e) {
      throw Exception('Gagal menghapus produk: $e');
    }
  }

  // Fungsi untuk hapus foto lama saat update produk dengan foto baru
  Future<void> deleteOldImage(String imageUrl) async {
    try {
      final uri = Uri.parse(imageUrl);
      final fileName = uri.pathSegments.last;
      
      await _supabase.storage
          .from(_storageBucket)
          .remove([fileName]);
    } catch (e) {
      throw Exception('Gagal menghapus foto lama: $e');
    }
  }
}
