/// Formats the address fields used by checkout and order details.
String formatFullAddress(Map<String, String> address) {
  final parts = <String>[];
  if ((address['detail'] ?? '').isNotEmpty) {
    parts.add(address['detail']!);
  }
  if ((address['kelurahan'] ?? '').isNotEmpty) {
    parts.add('Kel. ${address['kelurahan']}');
  }
  if ((address['kecamatan'] ?? '').isNotEmpty) {
    parts.add('Kec. ${address['kecamatan']}');
  }
  if ((address['kabupaten'] ?? '').isNotEmpty) {
    parts.add(address['kabupaten']!);
  }
  if ((address['kota'] ?? '').isNotEmpty) {
    parts.add(address['kota']!);
  }
  return parts.join(', ');
}
