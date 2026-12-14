import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:tintaku/models/product_model.dart';
import 'package:tintaku/pages/beranda/beranda_page.dart';
import 'package:tintaku/providers/auth_provider.dart';
import 'package:tintaku/providers/customer_provider.dart';
import 'package:tintaku/services/supabase_service.dart';

class _ProductServiceFixture extends SupabaseService {
  _ProductServiceFixture(this.products);

  final List<Product> products;

  @override
  Future<List<Product>> getAllProducts() async => products;
}

class _LoggedInAuthProvider extends AuthProvider {
  _LoggedInAuthProvider(SupabaseClient client) : super(supabaseClient: client);

  @override
  bool get isLoggedIn => true;
}

class _LoggedOutAuthProvider extends AuthProvider {
  _LoggedOutAuthProvider(SupabaseClient client) : super(supabaseClient: client);

  @override
  bool get isLoggedIn => false;
}

class _EmptyNameCustomerProvider extends CustomerProvider {
  _EmptyNameCustomerProvider(SupabaseClient client)
    : super(supabaseClient: client);

  @override
  String? get customerName => '';
}

Widget _buildHome(
  List<Product> products,
  SupabaseClient client, {
  bool isLoggedIn = true,
  TextScaler? textScaler,
}) => MultiProvider(
  providers: [
    ChangeNotifierProvider<AuthProvider>.value(
      value: isLoggedIn
          ? _LoggedInAuthProvider(client)
          : _LoggedOutAuthProvider(client),
    ),
    ChangeNotifierProvider<CustomerProvider>.value(
      value: _EmptyNameCustomerProvider(client),
    ),
  ],
  child: MaterialApp(
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(
        context,
      ).copyWith(textScaler: textScaler ?? MediaQuery.of(context).textScaler),
      child: child!,
    ),
    home: BerandaPage(productService: _ProductServiceFixture(products)),
  ),
);

void main() {
  testWidgets('beranda handles zero products and an empty customer name', (
    tester,
  ) async {
    final client = SupabaseClient(
      'https://example.supabase.co',
      'test-key',
      authOptions: const AuthClientOptions(autoRefreshToken: false),
    );
    await tester.pumpWidget(_buildHome([], client));
    await tester.pumpAndSettle();
    expect(find.text('P'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Belum ada produk tersedia'),
      300,
      scrollable: find.byType(Scrollable).first,
    );

    expect(find.text('Belum ada produk tersedia'), findsOneWidget);
  });

  testWidgets('beranda displays one product without assuming more exist', (
    tester,
  ) async {
    final client = SupabaseClient(
      'https://example.supabase.co',
      'test-key',
      authOptions: const AuthClientOptions(autoRefreshToken: false),
    );
    final product = Product(
      id: 'product-1',
      name: 'Epson 003 Black',
      description: 'Black ink',
      category: 'Epson',
      brand: 'Epson',
      stock: 5,
      price: 145000,
      imageUrl: '',
      createdAt: DateTime(2026),
    );

    await tester.pumpWidget(_buildHome([product], client));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Epson 003 Black'),
      300,
      scrollable: find.byType(Scrollable).first,
    );

    expect(find.text('Epson 003 Black'), findsOneWidget);
    expect(find.text('Belum ada produk tersedia'), findsNothing);
  });

  testWidgets('beranda header does not overflow when logged out', (
    tester,
  ) async {
    final client = SupabaseClient(
      'https://example.supabase.co',
      'test-key',
      authOptions: const AuthClientOptions(autoRefreshToken: false),
    );

    await tester.pumpWidget(
      _buildHome(
        [],
        client,
        isLoggedIn: false,
        textScaler: const TextScaler.linear(1.1),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Masuk'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
