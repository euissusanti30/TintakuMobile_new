// Menyimpan data alamat dan alamat terpilih sementara di memori.
// Penyimpanan alamat sementara (di memori), dipakai bersama oleh
// halaman Checkout dan halaman Daftar Alamat.
// Nanti bagian ini diganti dengan pemanggilan API ke server.

List<Map<String, String>> globalAddresses = [];

// Index alamat yang dipilih untuk pengiriman. -1 = belum ada alamat.
int globalSelectedAddress = -1;

/// Menyusun alamat lengkap dalam satu baris teks.
String formatFullAddress(Map<String, String> a) {
  final parts = <String>[];
  if ((a['detail'] ?? '').isNotEmpty) parts.add(a['detail']!);
  if ((a['kelurahan'] ?? '').isNotEmpty) parts.add('Kel. ${a['kelurahan']}');
  if ((a['kecamatan'] ?? '').isNotEmpty) parts.add('Kec. ${a['kecamatan']}');
  if ((a['kabupaten'] ?? '').isNotEmpty) parts.add(a['kabupaten']!);
  if ((a['kota'] ?? '').isNotEmpty) parts.add(a['kota']!);
  return parts.join(', ');
}

/// Menghapus alamat pada [index] dan merapikan alamat yang sedang dipilih.
void removeAddressAt(int index) {
  if (index < 0 || index >= globalAddresses.length) return;
  globalAddresses.removeAt(index);

  if (globalAddresses.isEmpty) {
    globalSelectedAddress = -1;
  } else if (globalSelectedAddress == index) {
    globalSelectedAddress = index >= globalAddresses.length ? globalAddresses.length - 1 : index;
  } else if (globalSelectedAddress > index) {
    globalSelectedAddress -= 1;
  }
}
