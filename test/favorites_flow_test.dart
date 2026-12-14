import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tintaku/models/favorite_store.dart';
import 'package:tintaku/models/product_model.dart';
import 'package:tintaku/pages/favorit/favorit_page.dart';
import 'package:tintaku/pages/produk/produk_page.dart';
import 'package:tintaku/services/supabase_service.dart';

class _ProductServiceFixture extends SupabaseService {
  @override
  Future<List<Product>> getAllProducts() async => [
    Product(
      id: 'product-1',
      name: 'Epson 003 Black',
      description: 'Black ink',
      category: 'Epson',
      brand: 'Epson',
      stock: 5,
      price: 145000,
      imageUrl: '',
      createdAt: DateTime(2026),
    ),
  ];
}

void main() {
  testWidgets('favoriting a catalog product adds it to the favorites list', (
    tester,
  ) async {
    globalFavorites.clear();
    addTearDown(globalFavorites.clear);
    await tester.pumpWidget(
      MaterialApp(home: ProdukPage(productService: _ProductServiceFixture())),
    );
    await tester.pump(const Duration(milliseconds: 800));
    await tester.pump();

    final productCard = find.ancestor(
      of: find.text('Epson 003 Black'),
      matching: find.byType(GestureDetector),
    );
    final favoriteButton = find.descendant(
      of: productCard.first,
      matching: find.byIcon(Icons.favorite_border_rounded),
    );
    await tester.tap(favoriteButton);
    await tester.pump();

    expect(isFavorite('Epson 003 Black'), isTrue);

    await tester.pumpWidget(const MaterialApp(home: FavoritPage()));
    await tester.pump();
    expect(find.text('Epson 003 Black'), findsOneWidget);
  });
}
