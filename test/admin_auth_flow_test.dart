import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:tintaku/admin/admin_pages.dart';
import 'package:tintaku/pages/customer/customer_shell.dart';
import 'package:tintaku/providers/auth_provider.dart';
import 'package:tintaku/providers/customer_provider.dart';

class _MemoryAuthProvider extends AuthProvider {
  _MemoryAuthProvider(SupabaseClient client) : super(supabaseClient: client);

  bool loggedIn = true;

  @override
  bool get isLoggedIn => loggedIn;

  @override
  Future<void> logout() async {
    loggedIn = false;
    notifyListeners();
  }
}

void main() {
  testWidgets('admin landing opens login and requires both credentials', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: AdminWelcomePage()));

    await tester.tap(find.text('Masuk Sebagai Admin'));
    await tester.pumpAndSettle();

    final loginButton = find.widgetWithText(ElevatedButton, 'Masuk');
    expect(loginButton, findsOneWidget);
    expect(tester.widget<ElevatedButton>(loginButton).onPressed, isNull);

    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), 'admin@example.com');
    await tester.pump();
    expect(tester.widget<ElevatedButton>(loginButton).onPressed, isNull);

    await tester.enterText(fields.at(1), 'password');
    await tester.pump();
    expect(tester.widget<ElevatedButton>(loginButton).onPressed, isNotNull);
  });

  testWidgets('returning to the store signs out and opens guest home', (
    tester,
  ) async {
    final client = SupabaseClient(
      'https://example.supabase.co',
      'test-key',
      authOptions: const AuthClientOptions(autoRefreshToken: false),
    );
    final authProvider = _MemoryAuthProvider(client);

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<AuthProvider>.value(value: authProvider),
          ChangeNotifierProvider<CustomerProvider>.value(
            value: CustomerProvider(supabaseClient: client),
          ),
        ],
        child: MaterialApp(home: const AdminWelcomePage()),
      ),
    );

    await tester.tap(find.text('Kembali ke aplikasi toko'));
    await tester.pumpAndSettle();

    expect(authProvider.isLoggedIn, isFalse);
    expect(find.byType(CustomerShell), findsOneWidget);
    expect(find.text('Masuk'), findsOneWidget);
  });
}
