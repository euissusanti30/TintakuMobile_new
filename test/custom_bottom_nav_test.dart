import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tintaku/widgets/custom_bottom_nav.dart';

void main() {
  testWidgets('center navbar button triggers onTabSelected callback', (tester) async {
    int? selectedTab;
    
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          bottomNavigationBar: CustomBottomNav(
            selectedIndex: 0,
            onTabSelected: (index) => selectedTab = index,
          ),
        ),
      ),
    );

    await tester.tap(find.byTooltip('Produk'));
    await tester.pump();

    expect(selectedTab, 2); // Produk is index 2

    await tester.pumpWidget(const SizedBox.shrink());
  });
}
