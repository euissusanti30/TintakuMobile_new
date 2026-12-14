class SavedAddress {
  const SavedAddress({
    required this.id,
    required this.recipientName,
    required this.phone,
    required this.detail,
    this.village,
    this.district,
    this.regency,
    this.city,
    required this.isDefault,
  });

  final String id;
  final String recipientName;
  final String phone;
  final String detail;
  final String? village;
  final String? district;
  final String? regency;
  final String? city;
  final bool isDefault;

  factory SavedAddress.fromJson(Map<String, dynamic> json) => SavedAddress(
    id: json['id'] as String,
    recipientName: json['recipient_name'] as String,
    phone: json['phone'] as String,
    detail: json['detail'] as String,
    village: json['village'] as String?,
    district: json['district'] as String?,
    regency: json['regency'] as String?,
    city: json['city'] as String?,
    isDefault: json['is_default'] as bool? ?? false,
  );

  Map<String, String> toFormValues() => {
    'nama': recipientName,
    'phone': phone,
    'detail': detail,
    'kelurahan': village ?? '',
    'kecamatan': district ?? '',
    'kabupaten': regency ?? '',
    'kota': city ?? '',
  };
}
