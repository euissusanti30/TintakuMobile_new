// Model untuk data produk dari Supabase
class Product {
  final String id;
  final String name;
  final String description;
  final String category;
  final String? brand;
  final int stock;
  final double price;
  final String? imageUrl;
  final DateTime createdAt;

  Product({
    required this.id,
    required this.name,
    required this.description,
    required this.category,
    this.brand,
    this.stock = 0,
    required this.price,
    this.imageUrl,
    required this.createdAt,
  });

  // Konversi dari JSON Supabase ke object Product
  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String,
      category: json['category'] as String? ?? '',
      brand: json['brand'] as String?,
      stock: (json['stock'] as num?)?.toInt() ?? 0,
      price: (json['price'] as num).toDouble(),
      imageUrl: json['image_url'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  // Konversi dari object Product ke JSON untuk insert/update
  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'description': description,
      'category': category,
      if (brand != null) 'brand': brand,
      'stock': stock,
      'price': price,
      'image_url': imageUrl,
    };
  }

  // Method untuk copy dengan perubahan
  Product copyWith({
    String? id,
    String? name,
    String? description,
    String? category,
    String? brand,
    int? stock,
    double? price,
    String? imageUrl,
    DateTime? createdAt,
  }) {
    return Product(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      category: category ?? this.category,
      brand: brand ?? this.brand,
      stock: stock ?? this.stock,
      price: price ?? this.price,
      imageUrl: imageUrl ?? this.imageUrl,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
