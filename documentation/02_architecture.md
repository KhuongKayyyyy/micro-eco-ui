# 02 — Architecture

## Pattern
`Screen (View) → GetxController (Rx state + logic) → data/service (static) → DioService → Backend`
There is no repository / use-case layer. Services are mostly **static methods**; controllers call e.g. `ProductService.searchProduct(...)` directly.
Exception: `AddressService` is an instance (field `dioService = Get.find<DioService>()`), but its `getAddresses()` is static.

## Bootstrap (`lib/main.dart`)
1. `WidgetsFlutterBinding.ensureInitialized()`
2. `EasyLocalization.ensureInitialized()`
3. (`dotenv.load` — **commented out**), (FCM — commented out)
4. Lock to portrait
5. `Get.putAsync(() => ThemeService().init())` — loads theme from SharedPreferences (`theme_mode`: light|dark|system)
6. `runApp(EasyLocalization(supportedLocales: en, vi, ko; path: assets/translations; child: MyApp))`; on web wrapped in `Center > SizedBox(width: 750)`
7. `MyApp`: configures `EasyLoading` (ring, gray900 background, statusSuccess color), `GetMaterialApp(initialRoute: AppRoutes.splash, getPages: AppPages.pages, initialBinding: AppBinding(), theme/darkTheme, themeMode: Obx on ThemeService)`; `builder` calls `AppSize.init(context)` and fixes textScaler at 1.0; tapping outside hides the keyboard.

## Dependency injection (GetX)
| Where | Registers |
|---|---|
| `AppBinding` (initialBinding) | `ThemeService`, `DioService`, `NavigationPayloadStore` — `lazyPut(fenix: true)` |
| `TabBinding` (route `/tabScreen`) | eager `Get.put`: `TabScreenController`, `HomeScreenController`, `SearchScreenController`, `FavoriteScreenController`, `CartScreenController`, `AccountScreenController` |
| Each `GetPage` in `AppPages` | `BindingsBuilder(() => Get.lazyPut(() => XxxController()))`; `ProductListPageController` and `ProductDetailScreenController` use `fenix: true` |

`DioService` and `SecureStorageService` are also Dart singletons (`factory` returns `_instance`), so `Get.find<DioService>()` and `DioService()` are the same object.

## Routing
- Route names: `lib/constants/app_routes.dart` (`/splash`, `/signIn`, `/signUp`, `/forgetPassword`, `/otp`, `/resetPassword`, `/tabScreen`, `/notification`, `/myOrders`, `/myDetail`, `/addressBook`, `/addAddress`, `/provinceSelect`, `/paymentMethods`, `/addNewCard`, `/notiSetting`, `/helpCenter`, `/customerService`, `/faqs`, `/productList`, `/productDetail`; declared but without a page: `/home`, `/search`, `/favorite`, `/cart`, `/account`, `/myReviews`, `/language`, `/logout`).
- Page + binding registration: `lib/common/routes/app_pages.dart`.

### Per-tab nested navigators (important)
`TabScreen` = `IndexedStack` of 5 `Navigator`s (created **once** in `TabScreenController.onInit`):
- Each navigator id = `instanceId*10 + index` (instanceId = microsecondsSinceEpoch, avoids GlobalKey collisions when the controller is recreated), key `Get.nestedKey(id)`.
- `onGenerateRoute`: looks up a `GetPage` in `AppPages.pages` by name (exact match → by `uri.path` → `{param}` template), builds a `GetPageRoute` with that page's binding; if nothing matches, returns the tab's root page.
- Tab order: `0 Home, 1 Search, 2 Favorite, 3 Cart, 4 Account`. (`enum TabType { home, hashtags, debate, badges, mentors }` keeps the old template names — only the index matters.)
- `TabScreenController.updatePage(i)`, `moveToTabByType(type)`, `navigatorIdForTab(type)`.

Two navigation styles coexist:
1. **Inside the current tab** (keeps the bottom bar): `AppNavigatorUtils.goToScreen(context, route, parameters: {...})` → saves params into `NavigationPayloadStore`, then `Get.toNamed(route, id: <current tab navigator>, parameters: ..., preventDuplicates: false)`. Or `Get.toNamed(route, id: tabController.navigatorIdForTab(TabType.home))` (Home → Notification).
2. **Root navigator** (covers the bottom bar): `Get.toNamed(route)` without id — used for the auth flow, address book, payment methods, product detail from product list, help center → customer service.

### Passing parameters
- `Get.parameters` (query string) — productList: `categoryId`, `categoryName`, `brandId`; productDetail: `productId`.
- With nested navigators `Get.parameters` can be empty → controllers fall back to parsing `Get.rawRoute?.settings.name`, then `NavigationPayloadStore.consume(route)`.
- `Get.arguments` — otp (`{'email'}`), provinceSelect (`{'address': 'Province, Ward'}`).
- Return values: `Get.back(result: ...)` — provinceSelect returns `{'province': ProvinceModel, 'ward': WardModel}`; paymentMethods returns `selectedCardId`.
- `ProductListPageController.onReady` also registers `ever(Get.routing.obs, ...)` to re-apply params when the route changes (the controller is reused because of `fenix`).

## BaseScreen (`lib/components/base/base_screen.dart`)
`abstract class BaseScreen<T extends GetxController> extends GetView<T>` — uses `HookBuilder` + `useEffect` to call `onInit(context)` / `onDispose(context)`; builds a `Scaffold` constrained to `maxWidth: 770`.
Overridable: `buildAppBar`, `buildBody` (required), `buildBottomNavigationBar`, `buildFloatingActionButton`, `floatingActionButtonLocation`, `backgroundColor`, `extendBody`, `extendBodyBehindAppBar`, `resizeToAvoidBottomInset`, `wrapWithSafeArea`, `setTopSafeArea`, `setBottomSafeArea`. The controller is accessed via `viewModel` (e.g. `TabScreen` uses `viewModel.currentIndex`).

## Utility services
| Service | Role |
|---|---|
| `SecureStorageService` | singleton, key enum `SecureStorageKey { fcmToken, accessToken, refreshToken, userRole }`; `save/get/delete/deleteAll` (logs values — note tokens leak into logs) |
| `ThemeService` (GetxService) | `themeModeRx`, `setThemeMode`, `toggleDark(bool)` |
| `NavigationPayloadStore` | route → params map; `save`, `read`, `consume` (read then remove) |
| `SnackBarService.showSnackBar(text)` | SnackBar with primary background, 800ms |
| `AppSize` | `statusBarHeight`, `bottomInset`, `screenWidth/Height`, `responsiveBottomInset` (initialized once) |
| `normalizeVietnameseForSearch` / `matchesVietnameseSearch` | lowercase, strip diacritics, `đ→d`, substring match |

## Design tokens

- **Colours**: `AppColors` (`constants/app_color.dart`) is the raw palette only. Widgets read semantic tokens via `context.appColors` (`AppSemanticColors` ThemeExtension in `constants/app_semantic_colors.dart`, light + dark sets): surface, surfaceMuted, textPrimary/Secondary/Muted, border, accent, danger, price, success, warning, info, badgeDiscount, promoBg/Fg, star. `color4880EE`/`colorCEDFFD` are deprecated aliases of `blue500`/`blue200`.
- **Typography**: type scale in `constants/app_typography.dart`, wired into `ThemeData.textTheme`; use `context.appText.<slot>` (display/headline/title/body/label) instead of literal font sizes. The font family is unchanged (Pretendard is not bundled).
- **Shape, size, motion**: `constants/app_design_tokens.dart` - `AppRadii` (8/12/16), `AppShadows` (card/raised/bar), `AppSizes` (icons, 48px touch target), `AppMotion` (fast 150ms, medium 250ms, slow 350ms, easeOutCubic; `AppMotion.duration(context, d)` returns zero when reduced motion is on).
- **Contrast (WCAG AA)**: text pairs verified >= 4.5:1, e.g. muted `#5F6773` on white 5.72, price `#C62828` on white 5.62, info `#2554B0` on `#EAF1FF` 6.23. The star colour is decorative (the number is shown beside it).
- **Text scale**: `main.dart` clamps the system text scale to 1.0-1.3; fixed-height cards/rails add height proportional to the scale.
- **Copy**: user-facing text goes through `tr()`; Vietnamese lives only in `assets/translations/vi.json`; Dart sources stay ASCII (use `\u` escapes for backend-matching literals).

## Standard UI feedback
- Full-screen loading: `EasyLoading.show/showSuccess/showError/showToast/dismiss`.
- List loading: `Skeletonizer` + `_XxxSkeletonCard`.
- Dialogs: `Get.dialog(SucessDialog(...))`, `Get.dialog(LogOutDialog())`.
