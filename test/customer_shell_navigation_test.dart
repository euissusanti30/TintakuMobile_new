import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:tintaku/models/order_model.dart';
import 'package:tintaku/models/product_model.dart';
import 'package:tintaku/pages/beranda/beranda_page.dart';
import 'package:tintaku/pages/customer/customer_shell.dart';
import 'package:tintaku/providers/auth_provider.dart';
import 'package:tintaku/providers/customer_provider.dart';
import 'package:tintaku/services/order_service.dart';
import 'package:tintaku/services/supabase_service.dart';

class _LoggedInAuthProvider extends AuthProvider {
  _LoggedInAuthProvider(SupabaseClient client) : super(supabaseClient: client);

  @override
  bool get isLoggedIn => true;
}

class _EmptyOrderService extends OrderService {
  @override
  Future<List<Order>> getMyOrders() async => [];
}

class _EmptyProductService extends SupabaseService {
  @override
  Future<List<Product>> getAllProducts() async => [];
}

void main() {
  testWidgets('continue shopping returns to the logged-in home tab', (
    tester,
  ) async {
    final client = SupabaseClient(
      'https://example.supabase.co',
      'test-key',
      authOptions: const AuthClientOptions(autoRefreshToken: false),
    );

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<AuthProvider>.value(
            value: _LoggedInAuthProvider(client),
          ),
          ChangeNotifierProvider<CustomerProvider>.value(
            value: CustomerProvider(supabaseClient: client),
          ),
        ],
        child: MaterialApp(
          home: CustomerShell(
            orderService: _EmptyOrderService(),
            productService: _EmptyProductService(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Pesanan'));
    await tester.pumpAndSettle();
    expect(find.text('Kembali ke Belanja'), findsOneWidget);

    await tester.tap(find.text('Kembali ke Belanja'));
    await tester.pumpAndSettle();

    expect(find.byType(BerandaPage), findsOneWidget);
    expect(find.text('P'), findsOneWidget);
  });
}
