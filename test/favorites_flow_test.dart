import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tintaku/models/favorite_store.dart';
import 'package:tintaku/pages/favorit/favorit_page.dart';
import 'package:tintaku/pages/produk/produk_page.dart';

void main() {
  testWidgets('favoriting a catalog product adds it to the favorites list', (
    tester,
  ) async {
    globalFavorites.clear();
    addTearDown(globalFavorites.clear);
    await tester.pumpWidget(const MaterialApp(home: ProdukPage()));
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
