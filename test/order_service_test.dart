import 'package:flutter_test/flutter_test.dart';
import 'package:tintaku/services/order_service.dart';

void main() {
  test('normalizes cart id and quantity fields for order_items', () {
    const productId = 'c0a80123-4567-489a-8abc-1234567890ab';

    expect(
      OrderService.prepareOrderItems([
        {'id': productId, 'jumlah': 2, 'harga': 145000},
      ]),
      [
        {'product_id': productId, 'quantity': 2, 'unit_price': 145000},
      ],
    );
  });

  test('rejects order items without a valid product id', () {
    expect(
      () => OrderService.prepareOrderItems([
        {'jumlah': 1, 'harga': 145000},
      ]),
      throwsArgumentError,
    );
  });

  test('rejects an empty order before any database insert', () {
    expect(() => OrderService.prepareOrderItems([]), throwsArgumentError);
  });
}
