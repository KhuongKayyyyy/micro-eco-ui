# Micro Eco UI

Flutter e-commerce app (package `ecommerce_app`, GetX + Dio, easy_localization) inspired by the CellphoneS mobile store.
It talks to the [micro-eco-be](https://github.com/KhuongKayyyyy) Spring Boot microservices through a single API gateway.

- Motion landing page: [`documentation/site/index.html`](documentation/site/index.html) (open it in a browser from a local clone)
- Knowledge base: [`documentation/README.md`](documentation/README.md) - architecture, networking, features, data models, conventions
- Backend integration plan and status: [`documentation/09_plan_backend_integration.md`](documentation/09_plan_backend_integration.md)

## Features

| Area | What works |
| --- | --- |
| Catalog | Home rails per category, brand tiles, usage-need cards, product list with sticky sort/filter bar and filter sheet |
| Search | Trending keywords, category shortcuts, server suggestions with prices, recent searches, sortable results |
| Product detail | Image gallery, per-variant price and stock, storage/colour pickers, warranty, grouped specs, jump tabs, sticky buy bar |
| Compare | Floating tray (up to 3, same category), side-by-side spec table, "only differences" toggle |
| Reviews | Rating histogram, star filters, helpful votes, report, write review (purchase required) |
| Auth | Sign in, sign up, 6-digit OTP, forgot/reset password, guest JWT with single-flight refresh |
| Cart | Guest cart merged on sign-in, select items, quantity stepper with stock cap, undo remove, voucher |
| Checkout | 2 steps: address book + shipping provider fee/ETA, then voucher + COD or online (demo) payment, Idempotency-Key |
| Orders | Status tabs, order detail with timeline, shipment tracking sheet, cancel, buy again |
| Account | Profile, avatar URL, change password, address book (HOME/OFFICE/OTHER, default) |
| Locale | Vietnamese (default) and English, 663 keys each |

## Screenshots

Captured on an Android emulator (Pixel, Android 17) against the local backend. All files are in
[`documentation/docs_assets/screenshots`](documentation/docs_assets/screenshots).

### Home and catalog

| Splash | Home | Rails | More rails |
| :---: | :---: | :---: | :---: |
| <img src="documentation/docs_assets/screenshots/01_splash.png" width="200"> | <img src="documentation/docs_assets/screenshots/02_home.png" width="200"> | <img src="documentation/docs_assets/screenshots/03_home_rails.png" width="200"> | <img src="documentation/docs_assets/screenshots/04_home_rails_more.png" width="200"> |
| **Product list** | **Scrolled list** | **Filter sheet** | **Search tab** |
| <img src="documentation/docs_assets/screenshots/09_product_list.png" width="200"> | <img src="documentation/docs_assets/screenshots/10_product_list_scrolled.png" width="200"> | <img src="documentation/docs_assets/screenshots/11_filter_sheet.png" width="200"> | <img src="documentation/docs_assets/screenshots/20_tab_search.png" width="200"> |

### Search

| Overlay | Suggestions | Results |
| :---: | :---: | :---: |
| <img src="documentation/docs_assets/screenshots/05_search_overlay.png" width="200"> | <img src="documentation/docs_assets/screenshots/06_search_suggest.png" width="200"> | <img src="documentation/docs_assets/screenshots/07_search_results.png" width="200"> |

### Product detail, reviews and compare

| Detail | Specs | Reviews block | All reviews |
| :---: | :---: | :---: | :---: |
| <img src="documentation/docs_assets/screenshots/12_pdp_top.png" width="200"> | <img src="documentation/docs_assets/screenshots/13_pdp_variants.png" width="200"> | <img src="documentation/docs_assets/screenshots/15_pdp_reviews.png" width="200"> | <img src="documentation/docs_assets/screenshots/16_reviews.png" width="200"> |
| **Write review** | **Compare tray** | **Compare** | **Compare specs** |
| <img src="documentation/docs_assets/screenshots/43_write_review.png" width="200"> | <img src="documentation/docs_assets/screenshots/17_compare_tray.png" width="200"> | <img src="documentation/docs_assets/screenshots/18_compare.png" width="200"> | <img src="documentation/docs_assets/screenshots/19_compare_specs.png" width="200"> |

### Cart, checkout and orders

| Empty cart (guest) | Cart | Checkout 1 | Checkout 1 (more) |
| :---: | :---: | :---: | :---: |
| <img src="documentation/docs_assets/screenshots/22_cart_guest.png" width="200"> | <img src="documentation/docs_assets/screenshots/44_cart.png" width="200"> | <img src="documentation/docs_assets/screenshots/45_checkout_step1.png" width="200"> | <img src="documentation/docs_assets/screenshots/46_checkout_step1_more.png" width="200"> |
| **Checkout 2** | **Order placed** | **Orders** | **Pending tab** |
| <img src="documentation/docs_assets/screenshots/47_checkout_step2.png" width="200"> | <img src="documentation/docs_assets/screenshots/49_order_success.png" width="200"> | <img src="documentation/docs_assets/screenshots/32_orders.png" width="200"> | <img src="documentation/docs_assets/screenshots/33_orders_pending.png" width="200"> |
| **Order detail** | **Detail (more)** | **Tracking** | |
| <img src="documentation/docs_assets/screenshots/34_order_detail.png" width="200"> | <img src="documentation/docs_assets/screenshots/35_order_detail_more.png" width="200"> | <img src="documentation/docs_assets/screenshots/36_tracking.png" width="200"> | |

### Auth and account

| Account (guest) | Sign in | Sign up | Forgot password |
| :---: | :---: | :---: | :---: |
| <img src="documentation/docs_assets/screenshots/23_account_guest.png" width="200"> | <img src="documentation/docs_assets/screenshots/24_sign_in.png" width="200"> | <img src="documentation/docs_assets/screenshots/25_sign_up.png" width="200"> | <img src="documentation/docs_assets/screenshots/26_forgot_password.png" width="200"> |
| **Account (user)** | **My details** | **Address book** | **New address** |
| <img src="documentation/docs_assets/screenshots/27_account_user.png" width="200"> | <img src="documentation/docs_assets/screenshots/28_my_detail.png" width="200"> | <img src="documentation/docs_assets/screenshots/29_address_book.png" width="200"> | <img src="documentation/docs_assets/screenshots/30_add_address.png" width="200"> |
| **Change password** | **Favorites** | **Payment methods** | **Notification settings** |
| <img src="documentation/docs_assets/screenshots/31_change_password.png" width="200"> | <img src="documentation/docs_assets/screenshots/21_tab_favorites.png" width="200"> | <img src="documentation/docs_assets/screenshots/38_payment_methods.png" width="200"> | <img src="documentation/docs_assets/screenshots/39_notifications.png" width="200"> |
| **Help center** | **FAQ** | **Customer service** | **Chat message sent** |
| <img src="documentation/docs_assets/screenshots/40_help.png" width="200"> | <img src="documentation/docs_assets/screenshots/41_faq.png" width="200"> | <img src="documentation/docs_assets/screenshots/42_customer_service.png" width="200"> | <img src="documentation/docs_assets/screenshots/42b_customer_service_sent.png" width="200"> |

Favorites, payment methods, notification settings, help, FAQ and the customer service chat still use local mock data
(no backend API yet). "My reviews" shows a coming-soon message: the backend has no reviews-by-user endpoint.

## Run locally

Prerequisites: Flutter 3.50+ (Dart 3.14), Android SDK, JDK 21, Maven, Docker (Redis), MongoDB on `localhost:27017`.

1. Backend (`micro-eco-be`): start Redis, then each service and the gateway.

   ```powershell
   docker start micro-eco-redis        # first time: docker compose up -d redis
   # in each of productService, inventoryService, reviewService, cartService, orderService,
   # userService, paymentService, shippingService, searchService, api-gateway:
   set MONGO_URI=mongodb://localhost:27017&& mvn spring-boot:run
   ```

   Ports: gateway 8000, product 8080, cart 8081, inventory 8082, order 8083, payment 8084,
   shipping 8085, user 8086, review 8087, search 8088.

2. App: create `.env` in the project root (not committed).

   ```
   API_GATEWAY_BASE_URL=http://localhost:8000/
   ```

3. Device or emulator: forward the gateway port, then run.

   ```powershell
   adb reverse tcp:8000 tcp:8000
   flutter pub get
   flutter run
   ```

4. Checks: `dart analyze lib` and `flutter test`.

### Notes

- On a corporate network that re-signs TLS (for example Zscaler), the emulator cannot load product
  images from external CDNs because it does not trust the corporate root CA. Install that CA on the
  emulator, or run on a real device, to see images.
- The app falls back to mock data only when `kUseMockData` is enabled.
