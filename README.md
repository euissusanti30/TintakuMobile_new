# TintaKu — Customer + Admin Flutter Apps (Local Mode)

This project contains two Flutter app entry points:
- Customer app: `lib/main.dart`
- Admin app: `lib/main_admin.dart`

Both use the existing TintaKu logo, printer-ink photos, manufacturer logos, and promo banners from `assets/img/`.

## Customer app
- Welcome / splash, Login, Registration
- Home with original promo banners, printer-brand shortcuts, product catalog, Smart Ink Finder
- Product details, favorites, cart, checkout, payment simulation, success page
- Order history, order detail, reviews
- Chat, profile, edit profile, address book, notifications

## Admin app
- Admin splash and login
- Dashboard and summary metrics
- Product management: search, brand filters, active/inactive status, edit, delete, add product
- Add/Edit Product form (uses available product photo assets)
- Order management with status filters
- Order detail and status update
- Customer list
- Sales report with daily / weekly / monthly sample charts
- Admin navigation to Dashboard, Produk, Pesanan, Pelanggan, and Laporan

## Admin demo login
- Email: `admin@tintaku.com`
- Password: `admin123`

This is a demo credential for local development only. Change it before any real deployment.

## Build separate APKs

The Android project has two product flavors. Open the project folder containing `pubspec.yaml`.

### Customer APK (TintaKu)
```bash
flutter clean
flutter pub get
flutter build apk --release --flavor customer -t lib/main.dart
```
Output:
`build/app/outputs/flutter-apk/app-customer-release.apk`

### Admin APK (TintaKu Admin)
```bash
flutter clean
flutter pub get
flutter build apk --release --flavor admin -t lib/main_admin.dart
```
Output:
`build/app/outputs/flutter-apk/app-admin-release.apk`

For running on a connected device:
```bash
flutter run --flavor customer -t lib/main.dart
flutter run --flavor admin -t lib/main_admin.dart
```

Windows helper scripts are also provided:
- `build_customer_apk.bat`
- `build_admin_apk.bat`

## Local-mode limitations
- No Firebase, remote API, or cloud database is used.
- Login and registration are simulated locally.
- Product CRUD, cart, orders, status, and customer data are held in memory; they reset when the app process is restarted.
- The Admin menu inside the Customer APK and the standalone Admin APK each run their own local app process. Because there is no shared database/server, data is not automatically synchronized between two separately installed APKs.
- Payments are simulations, not real payment transactions.
- Chat messages are not sent to a real admin.

For a multi-device live store, the next step is a shared backend or local database architecture. A separately installed customer APK and admin APK cannot share in-memory data.

## Included source
- Original Android/iOS/Desktop project scaffolding
- Existing product, logo, brand, and banner assets
- Full refreshed Customer UI and Admin UI source

## Build verification
The working environment used to prepare this source archive does not contain Flutter or Dart SDK, so APK compilation and `flutter analyze` could not be run here. Run the commands above on a computer with Flutter SDK installed. The original Android release signing configuration uses the debug keystore; configure a production keystore before Play Store release.
