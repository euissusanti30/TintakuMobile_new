// Titik masuk terpisah untuk aplikasi panel admin TintaKu.
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'admin/admin_pages.dart';
import 'core/tintaku_ui.dart';
import 'providers/auth_provider.dart';
import 'providers/customer_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: '.env');
  await Supabase.initialize(
    url: dotenv.env['SUPABASE_URL']!,
    publishableKey: dotenv.env['SUPABASE_ANON_KEY']!,
    debug: false,
  );
  runApp(const TintaKuAdminApp());
}

class TintaKuAdminApp extends StatelessWidget {
  const TintaKuAdminApp({super.key});
  @override
  Widget build(BuildContext context) {
    final text = GoogleFonts.poppinsTextTheme();
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => CustomerProvider()),
      ],
      child: MaterialApp(
        title: 'TintaKu Admin',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          pageTransitionsTheme: tintaPageTransitionsTheme,
          splashFactory: InkRipple.splashFactory,
          colorScheme: ColorScheme.fromSeed(
            seedColor: TintaColors.blue,
            primary: TintaColors.blue,
            secondary: TintaColors.royal,
            surface: Colors.white,
          ),
          scaffoldBackgroundColor: TintaColors.canvas,
          textTheme: text.apply(
            bodyColor: TintaColors.ink,
            displayColor: TintaColors.ink,
          ),
          appBarTheme: const AppBarTheme(
            backgroundColor: TintaColors.canvas,
            foregroundColor: TintaColors.ink,
            elevation: 0,
            surfaceTintColor: Colors.transparent,
          ),
          inputDecorationTheme: InputDecorationTheme(
            filled: true,
            fillColor: const Color(0xFFF8FAFE),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: TintaColors.line),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: TintaColors.line),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(
                color: TintaColors.blue,
                width: 1.5,
              ),
            ),
          ),
          elevatedButtonTheme: ElevatedButtonThemeData(
            style: ElevatedButton.styleFrom(
              backgroundColor: TintaColors.blue,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
        ),
        home: const AdminWelcomePage(),
      ),
    );
  }
}
