// Titik masuk aplikasi utama untuk pengguna TintaKu.
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'pages/welcome/welcome_page.dart';
import 'pages/customer/customer_login_page.dart';
import 'pages/customer/customer_register_page.dart';
import 'pages/customer/order_history_page.dart';
import 'pages/customer/order_detail_page.dart';
import 'pages/customer/customer_shell.dart';
import 'core/tintaku_ui.dart';
import 'package:provider/provider.dart';
import 'providers/auth_provider.dart';
import 'providers/customer_provider.dart';

void main() async {
  // Initialize Flutter bindings
  WidgetsFlutterBinding.ensureInitialized();
  
  // Load environment variables from .env file
  await dotenv.load(fileName: '.env');
  
  // Initialize Supabase with credentials from .env
  await Supabase.initialize(
    url: dotenv.env['SUPABASE_URL']!,
    publishableKey: dotenv.env['SUPABASE_ANON_KEY']!,
    debug: false,
  );
  
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final text = GoogleFonts.poppinsTextTheme();
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => CustomerProvider()),
      ],
      child: MaterialApp(
        title: 'TintaKu',
        debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        pageTransitionsTheme: tintaPageTransitionsTheme,
        splashFactory: InkRipple.splashFactory,
        colorScheme: ColorScheme.fromSeed(seedColor: TintaColors.blue, primary: TintaColors.blue, secondary: TintaColors.royal, surface: Colors.white),
        scaffoldBackgroundColor: TintaColors.canvas,
        textTheme: text.apply(bodyColor: TintaColors.ink, displayColor: TintaColors.ink),
        appBarTheme: const AppBarTheme(backgroundColor: TintaColors.canvas, foregroundColor: TintaColors.ink, elevation: 0, surfaceTintColor: Colors.transparent, centerTitle: false),
        cardTheme: CardThemeData(color: Colors.white, elevation: 0, surfaceTintColor: Colors.transparent, margin: EdgeInsets.zero, shape: RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(20)), side: BorderSide(color: TintaColors.line))),
        inputDecorationTheme: InputDecorationTheme(filled: true, fillColor: const Color(0xFFF8FAFE), hintStyle: const TextStyle(color: TintaColors.muted, fontSize: 12), border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: TintaColors.line)), enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: TintaColors.line)), focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: TintaColors.blue, width: 1.5))),
        elevatedButtonTheme: ElevatedButtonThemeData(style: ElevatedButton.styleFrom(backgroundColor: TintaColors.blue, foregroundColor: Colors.white, elevation: 0, minimumSize: const Size(0, 48), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)), textStyle: const TextStyle(fontWeight: FontWeight.w700))),
        snackBarTheme: SnackBarThemeData(behavior: SnackBarBehavior.floating, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
      ),
      home: const WelcomePage(),
      routes: {
        '/beranda': (context) => const CustomerShell(),
        '/customer-login': (context) => const CustomerLoginPage(),
        '/customer-register': (context) => const CustomerRegisterPage(),
        '/order-history': (context) => const OrderHistoryPage(),
      },
      onGenerateRoute: (settings) {
        if (settings.name == '/order-detail') {
          final orderId = settings.arguments as String?;
          if (orderId != null) {
            return MaterialPageRoute(
              builder: (context) => OrderDetailPage(orderId: orderId),
            );
          }
        }
        return null;
      },
      ),
    );
  }
}
