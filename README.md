# Ecom App

A Flutter e-commerce demo app with local persistence, product browsing, cart checkout, and account flows. UI uses Material 3; state and navigation use **GetX**; accounts, wishlist, orders, and session flags use **Hive CE** on device.

## Features

- **Authentication** — Sign up, login, logout, and a simple “forgot password” flow (local account store).
- **Home** — Pinned search entry, category chips (All, Electronics, Apparels, Grocery), promo banner carousel, popular products, filtered product lists, and recommendations.
- **Search** — Full-screen search with live text filtering, category filter chips, and optional sort (price low/high).
- **Product details** — Image carousel (`cached_network_image`), ratings, brand, delivery copy, wishlist toggle, add to cart.
- **Images** — Product image URLs are validated in the controller (`http`-aligned `Uri` rules); widgets load images with caching and loading/error states.
- **Cart** — Quantities, line totals, move item to wishlist, proceed to checkout.
- **Checkout** — Shipping address, payment method selection, place order (creates local order records).
- **Profile** — Account details (editable), wishlist, past orders with links to product detail and support request.
- **Settings** — App preferences and privacy policy screen.

Product catalog and prices are **in-app sample data** (no remote API).

## Tech stack

| Area        | Package / approach                          |
|------------|-----------------------------------------------|
| State / DI | `get`                                         |
| Storage    | `hive_ce`, `hive_ce_flutter`                  |
| Networking | `http` (URL validation); `cached_network_image` for images |

## Requirements

- [Flutter](https://docs.flutter.dev/get-started/install) SDK **^3.11.3** (see `pubspec.yaml`).
- A device or emulator (Android, iOS, desktop, or web as supported by your Flutter setup).

## How to build and run

From the project root (`ecom_app`):

```bash
flutter pub get
```

Run on a connected device or default simulator:

```bash
flutter run
```

Release builds (pick your target):

```bash
# Android APK
flutter build apk

# Android App Bundle (Play Store)
flutter build appbundle

# iOS (macOS + Xcode)
flutter build ios

# Windows
flutter build windows
```

Static analysis:

```bash
flutter analyze
```

Tests (if you add them under `test/`):

```bash
flutter test
```

## Project layout

| Path | Role |
|------|------|
| `lib/main.dart` | Hive init, adapters, `Get.put(AppController)`, app root |
| `lib/controllers/app_controller.dart` | Business logic, cart, auth, Hive boxes, URL helpers |
| `lib/views/app_view.dart` | Screens, navigation, product/cart UI |
| `lib/models/` | `Account`, `Product`, `OrderItem` and Hive types |

---

**Note:** `build_runner` is listed in `dev_dependencies` for tooling; Hive adapters in this project are registered manually in `main.dart`. If you add code generation later, use `dart run build_runner build` as needed.
