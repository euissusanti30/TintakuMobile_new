// Model untuk pesanan customer dengan detail item, status pembayaran, dan pengiriman.
class Order {
  // Identitas pesanan, pemesan, total harga, dan metadata waktu.
  final String id;
  final String customerId;
  final int totalAmount;
  final String shippingAddress;
  final String paymentMethod;
  final String paymentStatus; // pending/paid/failed
  final String orderStatus; // processing/shipping/delivered
  final DateTime createdAt;
  final List<OrderItem> items;

  Order({
    required this.id,
    required this.customerId,
    required this.totalAmount,
    required this.shippingAddress,
    required this.paymentMethod,
    required this.paymentStatus,
    required this.orderStatus,
    required this.createdAt,
    required this.items,
  });

  // Konversi dari JSON Supabase ke model Order
  factory Order.fromJson(Map<String, dynamic> json) {
    return Order(
      id: json['id'] ?? '',
      customerId: json['customer_id'] ?? '',
      totalAmount: json['total_amount'] ?? 0,
      shippingAddress: json['shipping_address'] ?? '',
      paymentMethod: json['payment_method'] ?? '',
      paymentStatus: json['payment_status'] ?? 'pending',
      orderStatus: json['order_status'] ?? 'processing',
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : DateTime.now(),
      items: json['order_items'] != null
          ? List<OrderItem>.from(
              (json['order_items'] as List).map((item) => OrderItem.fromJson(item)),
            )
          : [],
    );
  }

  // Konversi model Order ke JSON untuk dikirim ke API
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'customer_id': customerId,
      'total_amount': totalAmount,
      'shipping_address': shippingAddress,
      'payment_method': paymentMethod,
      'payment_status': paymentStatus,
      'order_status': orderStatus,
      'created_at': createdAt.toIso8601String(),
    };
  }
}

// Model untuk detail item dalam order (produk + jumlah + harga satuan)
class OrderItem {
  final String id;
  final String orderId;
  final String productId;
  final String productName;
  final int quantity;
  final int unitPrice;

  OrderItem({
    required this.id,
    required this.orderId,
    required this.productId,
    required this.productName,
    required this.quantity,
    required this.unitPrice,
  });

  // Konversi dari JSON Supabase ke model OrderItem
  factory OrderItem.fromJson(Map<String, dynamic> json) {
    return OrderItem(
      id: json['id'] ?? '',
      orderId: json['order_id'] ?? '',
      productId: json['product_id'] ?? '',
      productName: json['products']?['name'] ?? 'Produk',
      quantity: json['quantity'] ?? 0,
      unitPrice: json['unit_price'] ?? 0,
    );
  }

  // Konversi model OrderItem ke JSON untuk API
  Map<String, dynamic> toJson() {
    return {
      'order_id': orderId,
      'product_id': productId,
      'quantity': quantity,
      'unit_price': unitPrice,
    };
  }

  // Hitung subtotal item (quantity * unit_price)
  int getSubtotal() {
    return quantity * unitPrice;
  }
}
