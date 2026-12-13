// Model untuk data customer yang register
class Customer {
  final String id;
  final String email;
  final String name;
  final String address;
  final String? phone;
  final DateTime createdAt;

  Customer({
    required this.id,
    required this.email,
    required this.name,
    required this.address,
    this.phone,
    required this.createdAt,
  });

  // Konversi dari JSON Supabase ke object Customer
  factory Customer.fromJson(Map<String, dynamic> json) {
    return Customer(
      id: json['id'] as String,
      email: json['email'] as String,
      name: json['name'] as String,
      address: json['address'] as String,
      phone: json['phone'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  // Konversi dari object Customer ke JSON untuk insert/update
  Map<String, dynamic> toJson() {
    return {
      'email': email,
      'name': name,
      'address': address,
      'phone': phone,
    };
  }
}
