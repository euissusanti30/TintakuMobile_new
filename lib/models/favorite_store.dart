// Mengelola daftar produk favorit sementara yang dipakai lintas halaman.
// Penyimpanan produk favorit sementara (di memori).
// Nanti diganti pemanggilan API ke server.

List<Map<String, dynamic>> globalFavorites = [];

bool isFavorite(String nama) => globalFavorites.any((f) => f['nama'] == nama);

/// Menambah ke favorit kalau belum ada, menghapus kalau sudah ada.
/// Mengembalikan true jika sekarang menjadi favorit.
bool toggleFavorite({
  required String nama,
  required String gambar,
  required int harga,
  String? productId,
}) {
  final index = globalFavorites.indexWhere((f) => f['nama'] == nama);
  if (index != -1) {
    globalFavorites.removeAt(index);
    return false;
  }
  globalFavorites.add({'product_id': productId, 'nama': nama, 'gambar': gambar, 'harga': harga});
  return true;
}
