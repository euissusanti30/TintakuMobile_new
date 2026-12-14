import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tintaku/pages/customer/customer_login_page.dart';

void main() {
  testWidgets('customer login screen renders its form', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: CustomerLoginPage()));

    expect(find.text('Masuk ke Akun Anda'), findsOneWidget);
    expect(find.text('Email'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
    expect(find.widgetWithText(ElevatedButton, 'Login'), findsOneWidget);
  });

  testWidgets('customer login validates an empty email', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: CustomerLoginPage()));

    await tester.tap(find.widgetWithText(ElevatedButton, 'Login'));
    await tester.pump();

    expect(find.text('Email tidak boleh kosong'), findsOneWidget);
  });
}
