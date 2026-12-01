# TintaKu — Customer + Admin Redesign

## Shared visual system
- Navy `#0B2F70`, blue `#1557C0`, royal blue `#2678E8`.
- Light background `#F4F8FF`, white cards, soft outlines and rounded surfaces.
- Material 3 theme with Poppins typography.
- Original TintaKu logo, promotional banners, product photography, and brand images retained.

## Customer-side screens rebuilt
Welcome, Login, Register, Beranda, Smart Ink Finder, Product Catalog, Product Detail, Cart, Checkout, Payment, Payment Success, Order History, Order Detail, Review, Chat, Profile, Edit Profile, Address List, Add/Edit Address, Favorites, and Notifications.

## Admin-side screens added
Admin Splash, Admin Login, Dashboard, Product Management, Add/Edit Product, Order Management, Order Detail / Status Update, Customer List, and Sales Reports.

## Separate Android app flavors
- `customer`: `lib/main.dart`
- `admin`: `lib/main_admin.dart`

The Admin flow can also be opened from the Customer welcome/login/profile screens.

## Local data behavior
Admin product CRUD, status changes, customer list, demo orders, and sample reports are local in-memory data. A real shared customer/admin catalog needs shared persistent storage or an API; two different installed APKs have separate application sandboxes.

## Known limitation
No Admin Panel source code was present in the original ZIP. The Admin app has therefore been newly implemented from the supplied TintaKu Admin mockup. It is not a migration of existing Admin code.
