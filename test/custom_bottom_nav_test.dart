import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tintaku/pages/produk/produk_page.dart';
import 'package:tintaku/widgets/custom_bottom_nav.dart';

void main() {
  testWidgets('center navbar button opens the products page', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(bottomNavigationBar: CustomBottomNav(selectedIndex: 0)),
      ),
    );

    await tester.tap(find.byTooltip('Produk'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.byType(ProdukPage), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 800));
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
