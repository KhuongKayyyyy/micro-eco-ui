# 04 — Screens & features

Convention: `lib/screens/<feature>/<name>_screen.dart` + `<name>_screen_controller.dart`. Controllers extend `GetxController`; state is `.obs`/`Rx*`.

## Startup & Auth
| Screen | Route | Controller | Behavior |
|---|---|---|---|
| `SplashScreen` | `/splash` | – (StatefulWidget) | After 2s reads `accessToken`; **with or without a token** it does `Get.offAllNamed(/tabScreen)` (redirect to signIn is commented out) |
| `SignInScreen` | `/signIn` | `SignInController` | email + password; `isLoginEnabled` when both are filled. `signInWithEmail()` **does not call any API** → showSuccess → `Get.toNamed(/tabScreen)`. Google/Facebook buttons (logic commented out). `gotoSignUp`, `gotoForgetPassword` |
| `SignUpScreen` | `/signUp` | `SignUpScreenController` (empty) | Not implemented |
| `ForgetPasswordScreen` | `/forgetPassword` | `ForgetPasswordController` | enter email → `sendCode()` → `/otp` with `arguments {'email'}` |
| `OtpScreen` | `/otp` | `OtpScreenController` | 4 OTP boxes with auto focus move; `isCodeFille` when all 4 are filled; `verifyOtp()` → `/resetPassword` (no real verification) |
| `ResetPasswordScreen` | `/resetPassword` | `ResetPasswordScreenController` | new/confirm password; when they match → shows `SucessDialog` (triggered inside the text listener — see 06) |

## Main tabs — `TabScreen` (`/tabScreen`, `TabBinding`)
Bottom bar with 5 tabs, `IndexedStack` keeps each tab's state. See 02 for nested navigators.

### Home (index 0) — `HomeScreen` / `HomeScreenController`
- `loadHome()` → `fetchProductCategories()` (`ProductService.getProductCategories()`, root category API, mock fallback) then `fetchRails()`.
- Layout: search bar → banner carousel (static placeholder images) → root category chips (tap → ProductList) → one horizontal product rail per root category with a "View all" link (`AppRoutes.productList` with `categoryId`/`categoryName`).
- `fetchRails()` loads each rail in parallel with `ProductService.searchProduct(categoryId, page: 0, size: 10)` into `railProducts[categoryId]`; a missing key = loading (Skeletonizer); API error → `ProductModel.mockProducts`.
- `goToProductDetail(id)` → `Get.toNamed(/productDetail, parameters: {productId})`.
- `navigateToNotificationScreen()` → `/notification` inside the Home tab navigator.

### Search (index 1) — `SearchScreen` / `SearchScreenController`
- Left side: root categories (`rootCategories`); selecting one → `fetchBrandsByCategory(id)` → brand grid.
- Tapping a category/brand → `AppNavigatorUtils.goToScreen(context, AppRoutes.productList, parameters: {categoryId, categoryName, brandId?})` (opens inside the Search tab).
- API failure → empty lists (no mock).

### Favorite (index 2) — `FavoriteScreen` / `FavoriteScreenController`
- `favoriteProducts = ProductService.getFavoriteProducts()` (mock, synchronous).

### Cart (index 3) — `CartScreen` / `CartScreenController`
- `fetchCarts()` (mock, 2s). `addToCart(id, name, image, price, ...)` merges quantity when the id already exists; `itemCount` feeds the badge on the Cart tab icon (`TabScreen`). `removeItem`, `increaseQty`, `decreaseQty` (minimum 1; replaces the object because `CartModel` is immutable).
- Totals: `subTotal = Σ price*qty`, `vat = 0`, `shippingFee = 80` if the cart is not empty, `total`. `isCostExpanded` toggles the cost breakdown. Items are swipeable (Slidable) for delete. Quantity +/- and the cost expander are 48dp `IconButton`s with tooltips, live-region semantics and animated changes (`AppMotion`); decrease is disabled at 1. Prices formatted as `$ #,###`.

### Account (index 4) — `AccountScreen` / `AccountScreenController`
Menu: My Details, My Orders, Address Book, Payment Methods, Notification settings, FAQs, Help Center, Logout (dialog).
`goToMyDetail/NotiSetting/HelpCenter/Faqs/MyOrders` use `AppNavigatorUtils.goToScreen` (inside the tab); `goToAddressBook`, `goToPaymentMethods` use root `Get.toNamed`.

| Sub-screen | Route | Controller | Notes |
|---|---|---|---|
| `MyDetailScreen` | `/myDetail` | `MyDetailScreenController` | `UserService.getUserDetail()` (mock 1.5s) → fills TextEditingControllers (name, email, dob, phone, gender). No save yet |
| `MyOrderScreen` | `/myOrders` | `MyOrderScreenController` | Segments All/Pending/Processing/Shipping/Delivered/Returned/Cancelled → `OrderService.getOrders(type, page 1, limit 101)` (101 demo orders) |
| `AddressBookScreen` | `/addressBook` | `AddressBookScreenController` | `AddressService.getAddresses()` mock; default selection = `isDefault`; add button → `/addAddress`; `onEditAddress` is empty |
| `AddAddressScreen` | `/addAddress` | `AddAddressScreenController` | full name, phone, detailed address, type `home|office`, default flag; `goToProvinceSelect()` awaits a result → sets `province`, `ward` (district always empty — Vietnam removed the district level); `onFinish()` only does `Get.back()` (not saved) |
| `ProvinceSelectScreen` | `/provinceSelect` | `ProvinceSelectScreenController` | 2 steps `LocationPickStep.province → ward`; loads provinces (open-api.vn, sorted by name), selecting a province → `getWards(code)`; accent-insensitive search; "Use current location": geolocator → `placemarkFromCoordinates` → matches province/ward names (strips prefixes `thanh pho/tinh/tp`, `phuong/xa/thi tran`, picks the longest match); restores from `arguments['address']`; `confirmSelection()` → `Get.back(result: {province, ward})`; `reset`, `goBackToProvinceList` |
| `PaymentMethodScreen` | `/paymentMethods` | `PaymentMethodScreenController` | `PaymentMethodService.getPaymentMethods()` mock; first card = default; `onApply()` → `Get.back(result: selectedCardId)`; button → `/addNewCard`. Visa/Mastercard brand guessed from BIN (`PaymentCardBrand.fromCardNumber`) |
| `AddNewCardScreen` | `/addNewCard` | `AddNewCardScreenController` | card number / expiry / CVV; `isFilled`; `onAddCard()` shows SuccessDialog (not saved) |
| `NotiSettingScreen` | `/notiSetting` | `NotiSettingController` | 8 switches (`NotiSettingData` with `RxBool isSelected`), not persisted |
| `FaqScreen` | `/faqs` | `FaqScreenController` | type filter `all/general/account/service/payment/order`, page size 10 (scrolling within 250px of the end → `fetchMore`), search with 350ms debounce (`searchFaqsByType`) |
| `HelpCenterScreen` | `/helpCenter` | `HelpCenterScreenController` | → `/customerService` |
| `CustomerServiceScreen` | `/customerService` | `CustomerServiceScreenController` | `flutter_chat_ui` + `InMemoryChatController`, users `me`/`support`, sample messages; `onSend` only adds locally |

## Notifications
`NotificationScreen` (`/notification`) — `NotificationScreenController`: 4 mock notifications (order/promotion/billing/delivery), sorted descending by `notiTime`.

## Products
### ProductListPage (`/productList`) — `ProductListPageController` (fenix)
Input: `categoryId`, `categoryName`, `brandId` (Get.parameters → rawRoute query → NavigationPayloadStore).
On init: `_resolveCategoryNameById` (calls `getCategoryById` if the name is missing), `_loadBrands` (`getBrandsByCategory`, error → mock brands), `_loadArticles` (`getArticlesByCategory`), `fetchProducts()`.

Main state: `products`, `totalElements`, `isLoading`, `isLoadingMore`, `brands`, `articles`, `selectedFilter` (`ProductFilterType { popular, promotion, price, filter }`), `priceSortState` (`none|desc|asc`), `minPrice/maxPrice` (Decimal), `availableOnly`, `appliedAttributes`.

Actions:
- `onSelectBrand(brand)` → set brandId + reset fetch.
- `onSelectFilter(FilterSelection)` — tabs Popular / Promotion / Price / Filter.
- `selectFilterTabOnly()` — only highlights the "Filter" tab; the sheet applies the filters.
- `applyFilterSheet(FilterSheetApply{priceRange, availableOnly, attributes})` — from `FilterPopUp` (full bottom sheet).
- `applyPriceRange(range, sortState)` — from `PriceFilterPopUp` / `CriteriaList` "By price".
- `toggleAvailableOnly()`.
- `loadMoreProducts()` — size +20; on error the size is rolled back.
- `goToProductDetail(id)` → `Get.toNamed(/productDetail, parameters: {productId})` (root navigator).
- Getters: `currentHeaderLabel` (brand name if a brand is selected, else category name), `hasMoreProducts`, `remainingProductsCount`, `showFilterBarBadge`.
- `fetchProducts` error → shows `ProductModel.mockProducts`.

UI components (`product_list/components/`): `ProductBanner`, `BrandInCategoryList` (brand pills + "View all"), `CriteriaList`, `FilterList` (filter tabs + badge dot), `FilterPopUp`, `PriceFilterPopUp` (price slider, calls `getHighestPrice`), `ArticleList`/`Article` (opens `ArticleWebViewPage` via WebView), `FaqSection` (View all / question cards open `/faqs`, "Send question" opens `/customerService`). Filter chips show translated labels via `filterOptionLabel` (`filter.option.*` keys); `appliedAttributes` keep raw backend values. Filter sheets use `AppMotion` durations. Lists use `Skeletonizer` while loading.

The page body is a `CustomScrollView`: header/brands/criteria scroll away, `FilterList` is a pinned `SliverPersistentHeader` (sticky sort/filter bar), then a `SliverGrid` of `ProductItem`, then load-more, articles and FAQ.

`ProductItem` (shared card): `-X%` discount badge (replaces the tax label when discounted), `★ rating (reviewsCount)` row (hidden when 0), and a promo box shown only when `ProductModel.promoText` (`json['promoText']`) is set or the item is out of stock.

### ProductDetailScreen (`/productDetail`) — `ProductDetailScreenController` (fenix)
- `productId` from `Get.parameters['productId']` or `NavigationPayloadStore.consume(/productDetail)`.
- `_loadProductDetail` → `getProductDetailById` → `_loadStorageVariants(name)` (`products/storage-variants?name=`); if there are no variants → only the product itself.
- `onSelectStorage(i)` → calls `getProductDetailById(variant.id)` again.
- `onSelectColor(i)` → changes `selectedColorImage`; color price = digits extracted from `variant.value` (non-digits stripped), else `price`.
- `storageOptions` label = last `\d+\s?(TB|GB)` regex match in the product name.
- Errors: `errorMessage` in Vietnamese ("Không thể tải thông tin sản phẩm" = "Cannot load product information").
- Components: `ProductDetailHeader` (image gallery + YouTube video from `videoURL`, thumbnails), `ProductVariantSection` (storage + color), `ProductTechnicalInfoTable` (`attributes` grouped by `group`), `ProductRatingSection` (ratings — static data). Sticky bottom purchase bar: price (`displayPrice`, struck `originalPrice` when the selected variant is cheaper), "Add to cart" icon (`addToCart()`) and "Buy now" (`buyNow()` = add to cart, switch to Cart tab via `TabScreenController.updatePage(3)`, `Get.back()`). Both call `CartScreenController.addToCart` when registered and show a snackbar.

### P2 additions
- ProductList: `UsageNeedList` ("Shop by need" cards, shares `kUsageNeedOptions` with the filter sheet; `toggleUsageNeed` refetches), `BrandInCategoryList` shows brand logo tiles + "View all" when no brand is selected. All list components live in `screens/product/product_list/components/` (single copy).
- ProductDetail: jump tabs (Description / Specifications / Reviews) via `scrollToSection` + `Scrollable.ensureVisible`; colour tiles show thumbnail, name, price and a check badge when selected.
- `BackToTopScope` (`lib/components/general/back_to_top_scope.dart`): floating back-to-top button after 1.5 viewport heights, used on ProductList and ProductDetail.

## Design round updates

- All screens touched by P1/P2 read colours from `context.appColors`, text styles from `context.appText`, radii/shadows/motion from `app_design_tokens.dart`.
- Product card: favourite button has a 48px target and tooltip; prices use `formatPrice` (`common/utils/price_format.dart`).
- ProductDetail: error/no-data states show a message with a Retry action; section tabs, purchase bar buttons and the cart badge animate with `AppMotion` (reduced-motion aware).
- ProductList: filter sheet and FAQ/article copy come from translation keys (`filter.*`, `productList.faq*`); grid height scales with text scale.
- Home: rail height scales with text scale.
