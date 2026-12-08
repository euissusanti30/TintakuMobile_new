// Titik masuk aplikasi utama untuk pengguna TintaKu.
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'pages/welcome/welcome_page.dart';
import 'core/tintaku_ui.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final text = GoogleFonts.poppinsTextTheme();
    return MaterialApp(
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
    );
  }
}
