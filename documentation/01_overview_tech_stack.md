# 01 — Overview & Tech stack

## What the app is
A mobile e-commerce app for electronics (phones, watches, headphones…), styled like Vietnamese retailers such as Thế Giới Di Động / CellphoneS:
browse categories → product list with filters (price, brand, technical attributes) → product detail (storage/color variants, YouTube video, spec table, ratings) → cart, account (orders, address book, payment cards, FAQ, customer-service chat).

It is called "micro" because the UI talks to backend **microservices** (the product service runs separately, default `localhost:8080`).

## Current status
- **Wired to real APIs**: root categories, category by id, brands by category, product search (paging + filters), highest price, product detail, storage variants, articles by category, provinces/wards (open-api.vn).
- **Still mock / simulated delay**: sign-in (no API call, tapping goes straight to tabs), sign-up (empty screen), OTP/reset password, cart, orders (101 generated orders), FAQ, notifications, payment cards, user details, address book, Home products (`ProductService.getProducts` returns mock data), favorites, customer-service chat (in-memory).
- When the product API fails, many places **fall back to mock data** (category, brand, product list) so the UI keeps working.

## Tech stack (pubspec.yaml)
| Area | Package |
|---|---|
| SDK | Dart `^3.9.2`, Flutter (Material 3 default) |
| State / DI / Routing | `get ^4.7.3` (GetxController, Rx, Bindings, GetPage, nested navigators) |
| Hooks | `flutter_hooks` (used in `BaseScreen` to call onInit/onDispose) |
| HTTP | `dio ^5.9.2` |
| Storage | `flutter_secure_storage` (tokens), `shared_preferences` (theme) |
| Env | `flutter_dotenv` |
| i18n | `easy_localization` (supports en/vi/ko, fallback en; only `assets/translations/en.json` exists) |
| UI | `flutter_easyloading` (loading/toast), `skeletonizer` (skeleton loading), `flutter_animate`, `flutter_slidable` (swipe to delete cart items), `flutter_intl_phone_field` |
| Chat | `flutter_chat_ui`, `flutter_chat_core` |
| Media | `webview_flutter` (open articles), `youtube_player_flutter` (product video) |
| Location | `geolocator`, `geocoding` (pick province/ward from current location) |
| Other | `decimal` (price filter), `intl` (currency formatting), `diacritic` (accent-insensitive Vietnamese search) |

Font: `Pretendard` (referenced but not declared under `fonts:` in pubspec). Many code comments are in Korean (the code base originated from a Korean template); newer comments are English/Vietnamese.

## Running the app
```bash
flutter pub get
flutter run            # Android/iOS; on web the app is constrained to a 750px frame (main.dart _buildRunnableApp)
```
- To point to another product service: edit `.env` → `PRODUCT_SERVICE_BASE_URL=http://<host>:<port>/` **and** uncomment `await dotenv.load(fileName: '.env');` in `main.dart`. dotenv is currently not loaded, so `AppEnv` always falls back to `http://localhost:8080/` (on an Android emulator use `http://10.0.2.2:8080/`).
- Portrait only (`DeviceOrientation.portraitUp`). Text scale fixed at 1.0.
- `MissingPluginException` when using location: do a full rebuild (`flutter clean`, `pod install`); hot reload does not register native plugins.
