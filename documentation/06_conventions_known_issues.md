# 06 — Conventions, extending the app & known issues

## Code conventions
- Files/folders in `snake_case`; each screen: `xxx_screen.dart` + `xxx_screen_controller.dart` (some deviate: `sign_in_controller.dart`, `forget_password_controller.dart`, `fap_screen_controller.dart` (FAQ), `noti_setting_controller.dart`, `product_list_page(_controller).dart`).
- Controllers: `final isLoading = false.obs;` → `try { ... } finally { isLoading.value = false; }`; lists use `assignAll`.
- UI text via `tr('group.key')` (easy_localization), keys in `assets/translations/en.json`. Some Vietnamese text is hard-coded (filters, product detail errors, VND prices).
- Colors from `AppColors` (`primary` black, `gray100..900`, `statusError/Info/Warn/Success`); shared widgets `AppText`, `AppButton`, `AppTextField`, `GlobalAppBar`, `GlobalSearchBar`.
- List loading uses `Skeletonizer`; action loading uses `EasyLoading`.

## Adding a new screen
1. `lib/constants/app_routes.dart`: `static const String myReviews = '/myReviews';`
2. Create `lib/screens/tab/account/my_reviews/my_reviews_screen.dart` (extends `BaseScreen<MyReviewsScreenController>` or `GetView`) + its controller.
3. `lib/common/routes/app_pages.dart`: add `GetPage(name: AppRoutes.myReviews, page: () => MyReviewsScreen(), binding: BindingsBuilder(() { Get.lazyPut(() => MyReviewsScreenController()); }))`.
4. Navigate:
   - keep the bottom bar: `AppNavigatorUtils.goToScreen(context, AppRoutes.myReviews, parameters: {...})`
   - full screen: `Get.toNamed(AppRoutes.myReviews)`
5. In the controller read params with `Get.parameters[...]`, falling back to `Get.find<NavigationPayloadStore>().consume(route)` (nested navigators can leave `Get.parameters` empty).
6. Add translation keys to `en.json`.

## Replacing mocks with real APIs
Change the body of the relevant service (`cart_service`, `order_service`, `user_service`, …) to `Get.find<DioService>().get(...)`, keeping the same signature so controllers need no changes. APIs requiring login → `tokenType: TokenType.access`. Add `fromJson` to models that lack it (`AddressModel`, `UserDetail`, `FaqModel`, `Notification`).

## Known issues / tech debt (snapshot 2026-12-15)
1. **`.env` is not loaded**: `await dotenv.load(...)` is commented out in `main.dart` → `dotenv.env` is accessed before init (flutter_dotenv may throw `NotInitializedError`) or always falls back to `localhost:8080`. The `.env` file is currently empty (0 bytes).
2. **Duplicate component folders**: `screens/product/components/` and `screens/product/product_list/components/` are almost identical (article, brand_in_category_list, criteria_list, faq_section, filter_list, filter_pop_up, price_filter_pop_up, product_banner). `ProductListPageController` imports **from both**: `filter_list.dart` from `product/components`, while `filter_pop_up.dart` + `price_filter_pop_up.dart` come from `product_list/components`. The two copies of `filter_pop_up`/`price_filter_pop_up` have already drifted by a few hundred bytes → editing one copy may have no effect or cause type errors (two distinct `ProductFilterType` enums). Should be merged into one place.
3. **Duplicate route**: `AppRoutes.paymentMethods` is registered twice in `AppPages`.
4. **Refresh token calls `BaseURL.prod` (api.studychingu.com)** — a domain from the old template, not the e-commerce backend. The refresh response shape `result.accessToken` also comes from the template.
5. **No real auth**: Splash always goes to tabs; SignIn calls no API; SignUp is empty; OTP/reset do not verify. `ResetPasswordScreenController._checkPasswordValidation` opens `SucessDialog` on every text change once passwords match → multiple dialogs can stack; `onContinue` opens a dialog and immediately calls `Get.back()`.
6. **Home uses mock products** (`ProductService.getProducts`) even though `products/search` exists.
7. **Load more** sends `page=0` with a growing `size` instead of incrementing `page` → re-downloads the full list, wasteful for long lists.
8. **Inconsistent brand paths**: `brands`, `brands/{id}` but `brand/by-category/{category}` (singular) — check against the backend if you get 404s.
9. The `TabType` enum keeps old template names (`hashtags, debate, badges, mentors`) — only the index matters; tab icons in `ImagePaths` are also template icons (`tab_hashtag`, `tab_debate`…).
10. `SecureStorageService` logs token values.
11. `test/widget_test.dart` is the default counter test → `flutter test` will fail.
12. Font `Pretendard` is not declared in `pubspec.yaml` → falls back to the system font. `assets/html/` is declared in pubspec but the folder does not exist (build may warn). Only `en.json` exists although vi/ko are supported.
13. `AppColors.black` is `static var black;` (null) but is used in `AppTheme` (`foregroundColor`, text colors) → null colors.
14. Misspelled names to remember when grepping: `product_catergory.dart`, `faq_serivce.dart`, `token_reponse_dto.dart`, `fap_screen_controller.dart`, class `SucessDialog`, field `isCodeFille`.
15. The `Notification` model shares its name with Flutter's `Notification` (`package:flutter/widgets.dart`) — easy import conflicts.

## Debugging tips
- `LogInterceptor` is on by default → see requests/responses in the debug console.
- Product list shows data but no error even though the backend is down → it may be showing mock data because `catch (_)` swallows the error; put a breakpoint in `fetchProducts`.
- Params not reaching product list/detail → check `NavigationPayloadStore` and the navigator id (`AppNavigatorUtils.goToScreen` uses the current tab).
- Android emulator calling a local backend: use `10.0.2.2` instead of `localhost`; plain HTTP may require `usesCleartextTraffic` in `AndroidManifest.xml`.
