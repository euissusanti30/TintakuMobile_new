# TintaKu — Customer + Admin Flutter Apps

This project contains two Flutter app entry points:
- Customer app: `lib/main.dart`
- Admin app: `lib/main_admin.dart`

Both use the existing TintaKu logo, printer-ink photos, and manufacturer logos from `assets/img/`.

## Customer app
- Welcome / splash, Login, Registration
- Home with database-backed printer-brand shortcuts and product catalog, Smart Ink Finder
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
- Sales report from recorded order data
- Admin navigation to Dashboard, Produk, Pesanan, Pelanggan, and Laporan

## Supabase setup

Both entry points use Supabase Auth. Create administrator accounts in Supabase
Auth and assign `role = 'admin'` to their matching row in `public.users` using
the Supabase dashboard or a trusted administrative process. The application no
longer contains a demo administrator credential.

The migration `supabase/migrations/20261214000100_supabase_auth_policies.sql`
defines the application schema and RLS policies using `users.id =
auth.users.id`. Review the existing project schema before applying it. The
migration is source only; it is not run automatically by the app.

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

## Data behavior and limitations
- Authentication, customer profiles, catalog products, and orders are read from
  or written to Supabase. The admin customer list and order status updates also
  use the database; database/RLS failures are shown in the UI.
- Saved addresses now use `public.customer_addresses` with per-user RLS. Apply
  `supabase/migrations/20261214000200_customer_addresses.sql` before using this
  feature against Supabase.
- Cart contents, favorites, and chat messages still use
  in-memory state. They are not yet synchronized across devices or app restarts.
- Courier choices and shipping rates are still configured in the app, not
  loaded from Supabase.
- Payment UI is a local simulation; it does not confirm a real transaction.
- Promotional vouchers are not active until a database-backed promotion flow is
  configured.

## Included source
- Original Android/iOS/Desktop project scaffolding
- Existing product, logo, brand, and banner assets
- Full refreshed Customer UI and Admin UI source

## Build verification
Run `flutter analyze` and the relevant tests before release. The original
Android release signing configuration uses the debug keystore; configure a
production keystore before Play Store release.
