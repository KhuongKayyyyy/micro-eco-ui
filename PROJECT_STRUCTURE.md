# micro-eco-ui — Project Structure

> Flutter e-commerce app (package name `ecommerce_app`, title `Micro Ecommerce`).
> State management + DI + routing: **GetX**. HTTP: **Dio**. i18n: **easy_localization** (en / vi / ko).
> For detailed knowledge (KB) see the [`documentation/`](documentation/README.md) folder.

## Directory tree (excluding build/.dart_tool/.gradle/.idea)

```
micro-eco-ui/
├── pubspec.yaml              # deps: get, dio, easy_localization, flutter_secure_storage, skeletonizer,
│                             #       geolocator, geocoding, flutter_chat_ui, webview_flutter, youtube_player_flutter, decimal...
├── .env / .env.example       # PRODUCT_SERVICE_BASE_URL=http://localhost:8080/  (.env is currently empty, dotenv.load is commented out)
├── analysis_options.yaml     # flutter_lints
├── assets/
│   ├── icons/                # google.png, facebook.png, tab_*_on/off.png
│   └── translations/en.json  # only en.json exists (vi/ko are declared but have no file)
├── android/ ios/ web/ windows/ linux/ macos/   # platform runners (Flutter defaults, applicationId com.example.ecommerce_app)
├── test/widget_test.dart     # default counter test — NO LONGER valid for this app
└── lib/
    ├── main.dart             # bootstrap: EasyLocalization, ThemeService, portrait lock, EasyLoading, GetMaterialApp
    ├── common/
    │   ├── binding/          # app_binding.dart (global DI), tab_binding.dart (controllers of the 5 tabs)
    │   ├── enum/             # notification_type.dart, order_status_enum.dart
    │   ├── routes/           # app_pages.dart — list of GetPage + binding for each screen
    │   ├── services/         # app_size, navigation_payload_store, secure_storage_service, snack_bar_service
    │   ├── theme/            # theme_service.dart (light/dark/system, persisted in SharedPreferences)
    │   └── utils/            # app_navigator_utils.dart (navigation inside a tab's nested navigator),
    │                         # vietnamese_search_normalize.dart (accent-insensitive search)
    ├── components/           # shared widgets
    │   ├── base/base_screen.dart        # BaseScreen<T extends GetxController> — standard Scaffold skeleton
    │   ├── general/                     # app_button, app_text, app_textfield, global_app_bar, global_search_bar
    │   ├── dialog/                      # log_out_dialog, success_dialog (class SucessDialog)
    │   ├── auth/                        # google/facebook login buttons
    │   ├── account/                     # app_feature_item, faq_item, payment_card_component, cart/cart_item
    │   ├── notification/                # notification_components, noti_setting_item
    │   ├── order/                       # address_component, order_component, order_item_component
    │   └── product/                     # product_item, favorite_product_item, product_category_item, search_root_category_item
    ├── constants/
    │   ├── api_path.dart     # all endpoint paths
    │   ├── app_env.dart      # AppEnv.productServiceBaseUrl (reads .env, falls back to localhost:8080)
    │   ├── app_routes.dart   # route names
    │   ├── app_color.dart, app_theme.dart, image_path.dart, string_constant.dart (font Pretendard)
    ├── data/
    │   ├── dio/dio_service.dart                 # singleton Dio, BaseURL, TokenType, get/post/put/patch/delete/download
    │   ├── dio/dio_interceptor/dio_interceptor.dart  # attaches Bearer token, refreshes on 401
    │   ├── dio/error/error_exception_type.dart  # Timeout/Server/TokenMissing/Network Exception
    │   ├── dtos/token_reponse_dto.dart
    │   └── service/          # per-domain services (static methods). Real API: product, product_category, brand, article, address (province).
    │                         # Mock: cart, order, faq, notification, payment_method, user, address book
    ├── model/                # address, card, faq, notification, article/, brand/, cart/, order/, product/, user/
    └── screens/              # each screen = <name>_screen.dart + <name>_screen_controller.dart
        ├── splash_screen.dart
        ├── auth/             # sign_in, sign_up (empty), forget_password, otp, reset_password
        ├── notifications/
        ├── product/
        │   ├── components/                # ⚠ DUPLICATE of product_list/components (see documentation/06)
        │   ├── product_list/              # product_list_page(+controller), article_webview_page, components/
        │   └── product_detail/            # product_detail_screen(+controller), components/ (header, rating, tech table, variant)
        └── tab/
            ├── tab_screen.dart, tab_controller.dart   # IndexedStack of 5 tabs, one nested Navigator per tab
            ├── home/  search/  favorite/  cart/
            └── account/      # account_screen + address_book (list/add/province_select), customer_service (chat),
                              # faq, help_center, my_detail, my_order_screen, notifications (settings), payment_method (list/add card)
```

## High-level runtime flow

```
main() → EasyLocalization.ensureInitialized → ThemeService.init → runApp(EasyLocalization(MyApp))
MyApp → GetMaterialApp(initialRoute: /splash, getPages: AppPages.pages, initialBinding: AppBinding)
SplashScreen (2s) → Get.offAllNamed(/tabScreen)   # goes straight to tabs, login not enforced yet
TabScreen (TabBinding) → IndexedStack[Home, Search, Favorite, Cart, Account] — one nested Navigator per tab
Screen → Controller (GetxController, Rx state) → data/service/* → DioService → backend
```

## Backends in use

| Base URL | Used for |
|---|---|
| `AppEnv.productServiceBaseUrl` (default `http://localhost:8080/`) | product, category, brand, article (product microservice) |
| `BaseURL.address` = `https://provinces.open-api.vn/api/v2` | province / ward lists |
| `BaseURL.dev` = `http://34.47.125.196:3000/` | Dio default when no baseUrl is passed |
| `BaseURL.prod` = `https://api.studychingu.com/` | only used by the refresh-token interceptor |
