# 04 — Screens & features

Convention: `lib/screens/<feature>/<name>_screen.dart` + `<name>_screen_controller.dart`. Controllers extend `GetxController`; state is `.obs`/`Rx*`.

## Startup & Auth
| Screen | Route | Controller | Behavior |
|---|---|---|---|
| `SplashScreen` | `/splash` | – (StatefulWidget) | After 2s calls `AuthSession.ensureSession()` (guest token on first launch, offline start allowed) then `Get.offAllNamed(/tabScreen)` |
| `SignInScreen` | `/signIn` | `SignInController` | email + password -> `AuthService.login` (`POST api/v1/auth/login`), shows friendly errors (wrong password / inactive account). On success: `completeAuthFlow` (back to the screen that asked via `requireLogin()`, else `/tabScreen`). The guest cart is merged into the user cart by `CartMergeHelper` (Phase 2). Google/Facebook buttons are still placeholders. Opened by `requireLogin()` (`lib/common/utils/auth_guard.dart`) with `arguments {'fromGuard': true}` |
| `SignUpScreen` | `/signUp` | `SignUpScreenController` | full name, email, phone (VN format `0|+84` + 3/5/7/8/9 + 8 digits), password + confirm (show/hide, 3-level strength hint, min 8), terms checkbox; `POST api/v1/auth/register` returns the tokens, so the user is logged in right away (same `completeAuthFlow`). Duplicate email (409) -> field error |
| `ForgetPasswordScreen` | `/forgetPassword` | `ForgetPasswordController` | email -> `POST auth/forgot-password`; the OTP echoed by the backend is never read or shown; then `/otp` with `arguments {'email'}` |
| `OtpScreen` | `/otp` | `OtpScreenController` | 6 boxes (BE OTP is 6 digits): auto-advance, backspace goes back, pasting digits spreads them (a 6 digit paste fills all boxes), resend with a 60s countdown (`forgot-password` again), `POST auth/verify-otp` -> `/resetPassword` with `{email, otp}`; wrong/expired code shown under the boxes |
| `ResetPasswordScreen` | `/resetPassword` | `ResetPasswordScreenController` | new + confirm password (min 8, must match) -> `POST auth/reset-password`; `SucessDialog` only after a successful submit, its button returns to the sign-in screen |

Shared auth widgets: `lib/components/auth/auth_widgets.dart` (`AuthFieldLabel`, `AuthPasswordField`, `AuthSubmitButton`). Auth models: `lib/model/auth/auth_response.dart`, `user_profile_model.dart`. API calls and error mapping: `lib/data/service/auth_service.dart`.
`AppBinding` listens once to `AuthSession.sessionExpired` and shows `auth.sessionExpired` when a signed-in user lost the session.

## Main tabs — `TabScreen` (`/tabScreen`, `TabBinding`)
Bottom bar with 5 tabs, `IndexedStack` keeps each tab's state. See 02 for nested navigators.

### Home (index 0) — `HomeScreen` / `HomeScreenController`
- `loadHome()` → `fetchProductCategories()` (`ProductService.getProductCategories()`, root category API, mock fallback) then `fetchRails()`.
- Layout: search bar → banner carousel (static placeholder images) → root category chips (tap → ProductList) → one horizontal product rail per root category with a "View all" link (`AppRoutes.productList` with `categoryId`/`categoryName`).
- `fetchRails()` loads each rail in parallel with `ProductService.searchProduct(categoryId, page: 0, size: 10)` into `railProducts[categoryId]`; a missing key = loading (Skeletonizer); API error → `ProductModel.mockProducts`.
- `goToProductDetail(id)` → `Get.toNamed(/productDetail, parameters: {productId})`.
- `navigateToNotificationScreen()` → `/notification` inside the Home tab navigator.

### Search (index 1) — `SearchScreen` / `SearchScreenController`
- The search bar at the top is read-only: a tap opens the search overlay (`/search`, root navigator).
- Left side: root categories (`rootCategories`); selecting one → `fetchBrandsByCategory(id)` → brand grid.
- Tapping a category/brand → `AppNavigatorUtils.goToScreen(context, AppRoutes.productList, parameters: {categoryId, categoryName, brandId?})` (opens inside the Search tab).
- API failure → empty lists (no mock).

### Search overlay (`/search`) — `SearchOverlayScreen` / `SearchOverlayController` (Phase 6)
- Opened with `Get.toNamed(AppRoutes.search)` from the Home and Search tab search bars (`GlobalSearchBar(onTap: ...)`), on the root navigator so it covers the tab bar (fade-in). Optional `arguments` = initial keyword.
- Header (accent colour): back, autofocused text field (hint `home.searchHint`, keyboard action = search), clear (x) button when there is text.
- Empty input: recent searches (`RecentSearchStore`, shared_preferences, max 10, newest first, case-insensitive de-dupe, per-chip remove + "Clear all"), trending keywords (`search/trending-keywords`, hidden when empty or failing), root category 2-column tiles (`SearchCategoryTile`) -> ProductList with `categoryId`/`categoryName`.
- Typing (300 ms debounce, stale responses dropped by a request counter): "Search for X" row, "Did you mean" chips (`search/suggest` merged with product suggestion names, max 8), suggested categories (client-side accent-insensitive match with `matchesVietnameseSearch` over `GET product-categories`, max 6), suggested products (`products/suggest`, max 10, `SuggestProductRow`: thumbnail, 2-line name, red price from the suggestion itself; tap -> PDP). Skeletons per block, error row with Retry for product suggestions, "No suggestions for X" when everything is empty.
- Submit / chip tap -> saves to recent -> `/searchResults` with the keyword as `arguments`.

### Search results (`/searchResults`) — `SearchResultsScreen` / `SearchResultsController` (Phase 6)
- App bar: back + keyword box (tap = back to the overlay to edit).
- Sort chips: Popular / Price low-high / Price high-low / Newest (`SearchSort`). Result count line ("N results for X").
- Grid = `ProductItem` with `ProductListPage.productGridDelegate`; skeleton grid while loading; page-based "See N more products" (size 20) with retry label on failure.
- Data: `SearchService.searchProducts` -> `products/search?keyword=` with server sort (`price` asc/desc, `id` desc for Newest) and paging; client-side match on the cached `GET products` catalog only when that call fails (unpriced items sorted last, `sortSearchMatches`).
- Empty: recent keyword chips ("Try these searches") + `EmptyState` "No results for X" with "Edit search". Error: `EmptyState` with Retry.
- Not included yet: ProductList filter bar / facets on keyword results (now possible, `products/search` takes `keyword` together with the attribute filters).

### Favorite (index 2) — `FavoriteScreen` / `FavoriteScreenController`
- `favoriteProducts = ProductService.getFavoriteProducts()` (mock, synchronous).

### Cart (index 3) — `CartScreen` / `CartScreenController`
- Real cart via `CartService` (`api/v1/cart...`, guest or user Bearer). State: `cart` (`CartModel`), `isLoading`, `errorMessage`; all server calls run through one serialized queue so late responses never overwrite newer optimistic state. `fetchCart`, `refreshOnTabOpen` (called by `TabScreenController.updatePage(3)`), reload when `AuthSession.loggedIn` changes (login, logout). `itemCount` (tab badge) = `totalItems`, 0 on error.
- Mutations: `addToCart({productId, sku, quantity})` (returns `AppException?`), `updateQuantity` (optimistic + rollback, min 1), `toggleSelect` / `toggleSelectAll` (`PUT items/{id}` with `quantity` + `selected`), `removeItem` (undo snackbar re-adds), `applyVoucher` / `removeVoucher`. Voucher discount is stale on the BE after selection changes, so it is re-applied after each write.
- Totals come from the BE: `subtotal` counts selected items only, `total = subtotal - voucherDiscount`. No shipping/VAT here (Checkout, Phase 3).

### Checkout (`/checkout`, `CheckoutScreen` + `CheckoutScreenController`)
- Step 1 Info: items, customer, delivery address (`AddressPickerSheet`), shipping method, order note (max 500 chars, sent as `note`).
- Shipping method: one tile per provider (GHN / GHTK / VNP). After an address is chosen the controller loads one `shipping/fee-estimate?providerCode=` per provider (`feeEstimates`); each tile shows its own fee and ETA, "Calculating fee..." while loading and "Fee unavailable for this address" when that provider failed. The chosen provider is sent as `shippingProvider`.
- Step 2 Payment: voucher, COD / online (demo), summary with the chosen provider's fee, place order.
- 409 `INSUFFICIENT_RESOURCE`: dialog lists each short line ("name: n left, you requested m") from the error `details`; `CART_LOCKED` maps to `error.cartLocked`. The backend clears the purchased cart lines; after online confirm the order is re-read so the success screen shows Paid or Payment failed.
- Not verified on a device.
- UI: select-all header + count, item rows (checkbox, thumbnail, 2-line name, accent unit price + line total, `QuantityStepper`, delete icon, Slidable delete), sold-out rows greyed and not selectable, voucher row (field + apply, applied chip with remove), sticky footer (subtotal, discount, total, "Buy now (n)" disabled with nothing selected; shows a coming-soon snackbar until Phase 3). Empty state and error state use `EmptyState`; loading uses a skeleton. Prices via `formatPrice` (VND).
- Reusable: `components/general/quantity_stepper.dart`, `components/general/empty_state.dart`.
- Guest cart merge on login/sign-up: `CartMergeHelper.runWithMerge` (`lib/data/service/`) reads the guest cart before the user tokens are saved, runs the auth call, re-adds each item (failures logged and ignored), then refreshes the cart.

### Account (index 4) — `AccountScreen` / `AccountScreenController`
Header card (reacts to `AuthSession.loggedIn`): guest -> "Welcome" card with Sign in / Register buttons (`requireLogin()` / `/signUp`); signed in -> avatar (network image from `avatarUrl`, initial circle as fallback), full name, email and phone from `GET api/v1/users/me` (`AuthService.getMe`, reloaded on login and each time the Account tab opens; failure shows a tap-to-retry line). My Details pushes the saved profile into the header.
Menu: My Orders, My Details, Address Book, Change password, Payment Methods (all behind `requireLogin()`), Notification settings, FAQs, Help Center, Logout (only when signed in). Payment methods, Notification settings, FAQs and Help center are still mock screens.
Logout: translated confirm dialog -> `POST auth/logout` (errors ignored) -> `AuthSession.clear()` -> `ensureSession()` (new guest token) -> switch to the Home tab.
`goToMyDetail/NotiSetting/HelpCenter/Faqs/MyOrders` use `AppNavigatorUtils.goToScreen` (inside the tab); `goToAddressBook`, `goToChangePassword`, `goToPaymentMethods` use root `Get.toNamed`.

| Sub-screen | Route | Controller | Notes |
|---|---|---|---|
| `MyDetailScreen` | `/myDetail` | `MyDetailScreenController` | `UserService.getMe()` (`GET users/me`); spinner, error + Retry. Avatar circle (network image or initial) + "Change avatar" sheet with a URL field (http/https check, `PATCH users/me/avatar`) and a "Remove avatar" button when an avatar exists (`DELETE users/me/avatar`, then reload). Fields: full name, phone (VN format via `FormValidators`), email read-only with note. "Save changes" enabled only when name/phone changed; inline errors; `PUT users/me {fullName, phone}`; success snackbar and Account header refresh. Link row to Change password (rule: 8+ chars with a letter and a digit; on success the user is signed out, because the backend revokes refresh tokens, and Sign in opens with a message). No date of birth / gender (not in BE) |
| `ChangePasswordScreen` | `/changePassword` | `ChangePasswordScreenController` | Current / new / confirm (`AuthPasswordField` show/hide), `PasswordStrengthHint`, rules: new >= 8 chars, new != current, confirm matches; button enabled when all filled. `PATCH users/me/password`; 400 "Current password is invalid" shown inline on the current field; success -> pop + snackbar. Entry: Account menu and My Details |
| `MyOrderScreen` | `/myOrders` | `MyOrderScreenController` | `OrderService.getOrders()` (`GET api/v1/orders`, newest first) once; tabs All / Pending payment / Processing (PAID, PACKING) / Shipping / Delivered / Cancelled / Refund (REFUND_PENDING, REFUNDED) filter the list client side and show a count. Pull to refresh, skeleton, `EmptyState` per tab, error + Retry. `OrderCard` = short code (8 chars), `StatusPill`, local date (`createdAt`), first item (`OrderThumbnail` + name, "+n more products" from `itemCount`), payment status, total; tap -> `/orderDetail` |
| `OrderDetailScreen` | `/orderDetail` (`orderId` parameter / `NavigationPayloadStore`) | `OrderDetailScreenController` (fenix) | `GET api/v1/orders/{id}` + address from `users/me/addresses` (fallback text when missing). Status header (big `StatusPill`, hint `orderStatus.hint.*`, full id + copy, placed / last updated dates), `TimelineStepper` (newest first), Shipment section (carrier, tracking code, "Track shipment" -> `ShipmentTrackingSheet` with carrier events from `shipping/tracking/{code}`) when a provider or tracking code exists, address, order note, items (`OrderThumbnail`, name, variant label, SKU, unit price x qty, line total), `PriceSummaryCard`, payment method/status. Bottom bar: Cancel (PENDING_PAYMENT/PAID, confirm dialog), Confirm received (SHIPPING), Buy again (re-adds items, opens Cart tab), Write review (DELIVERED; one product opens `/writeReview` directly, several distinct products show a picker sheet; the server decides verified purchase). A 409 `INVALID_ORDER_STATE` shows `error.invalidOrderState` and reloads. Actions refresh detail + list. Opened from My Orders and from Order success "View order" (Account tab navigator) |
| `ReviewListScreen` | `/reviews` (arguments `productId`, `productName`) | `ReviewListScreenController` | `GET api/v1/products/{id}/reviews` (plain list of APPROVED reviews plus the caller's own, newest first; client-side filter and paging 10 per "Show more" so the summary and chip counts stay exact). Summary card (average/5, `StarRatingBar`, count, `RatingHistogram`), filter chips with counts (All, With photos only when some review has images, 5..1 stars), `ReviewCard` list (avatar initial, `authorName` with masked user id fallback, stars + label `review.ratingLabel1..5`, Purchased tag from the server, Awaiting approval only on the caller's own non-approved review, title, content, photos, relative time, "Helpful (n)" optimistic, once per user on the backend, repeat shows `review.alreadyVoted`, login required; overflow -> report sheet Spam / Offensive / Incorrect / Other sent as `{reason}`, repeat shows `review.alreadyReported`), pull to refresh, empty / filtered-empty / error states, sticky "Write a review" |
| `WriteReviewScreen` | `/writeReview` (arguments `productId`, `productName`, optional `orderId`) | `WriteReviewScreenController` | `StarRatingInput` (5 x 48dp stars with Semantics/tooltip, label under), comment field (empty or 15-2000 chars, counter, inline errors after first submit), publish note ("published right away, one review per product"), sticky submit with spinner. Success -> `Get.back(result: ReviewModel)` + snackbar `review.submitSuccess` (reviews are APPROVED at once); 409 -> `review.errorAlreadyReviewed`; 403 -> `review.errorNotPurchased`. No attribute chips (BE has no attribute fields). Callers use `requireLogin()` first |
| `AddressBookScreen` | `/addressBook` | `AddressBookScreenController` | `GET users/me/addresses` (default first, accent border + badge). Card: type tag (Home / Office / Other), edit (opens `/addAddress` with the address), delete (confirm dialog, special text for the default; `DELETE` then reload because the BE promotes another default), "Set as default" on non-default cards (`PUT` with `defaultAddress: true`). Spinner, error + Retry, empty state, pull to refresh, per-card busy state, sticky "Add Address" bar |
| `AddAddressScreen` | `/addAddress` (optional argument `UserAddressModel` = edit mode) | `AddAddressScreenController` | Recipient name, phone (VN format), location row → `/provinceSelect` (province → `city`, ward → `ward`, `district` = ''), street, address type chips HOME / OFFICE / OTHER (sent as `type`), "Set as default" switch (locked on when editing the current default; the BE returns 400 when unsetting it, so the request always keeps `true`). Inline errors. Saves itself (`POST` or `PUT users/me/addresses`) and closes with `Get.back(result: savedModel)`; used by Address Book and the checkout `AddressPickerSheet` "Add new address". Quick paste removed |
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
- `_loadDetail(id)` → `getProductDetailById` (`GET api/v1/products/{id}/detail`). One call per product; no `storage-variants` call (endpoint path and service method removed in Phase 9).
- Storage/config tiles come from `configs[]` of the detail (label = `configName`, price below it; shown only when there are 2+ configs; selected = `selected` flag). `onSelectConfig(i)` loads that config's `productId` detail.
- Colour tiles come from `variants[]` (one per SKU: `color`, `image`, `price`, `stockQuantity`). The first in-stock colour is selected on load. Out-of-stock colours look muted ("Out of stock" instead of the price) but stay selectable. `onSelectColor(i)` changes the main image.
- Price row under the title (`ProductPriceStockBlock` in `product_detail_screen.dart`): sale price of the selected SKU (fallback `salePrice`), struck list price (SKU `listPrice`, fallback `listPrice`) when higher, `-X%` badge (computed from the SKU list/sale price; product `discountPercent` when the SKU has no price), stock label and a "Warranty N months" chip when `warrantyMonths > 0`.
- Stock label per selected SKU: "In stock" / "Only N left" (N <= 5) / "Out of stock". `stockQuantity == null` (inventory service down) = unknown: no label, buying stays enabled. Stock 0 disables "Add to cart" and "Buy now" in the sticky bar (muted surface, muted text, `Semantics.enabled=false`).
- Rating: header shows `averageRating` + `(totalReviews reviews)`; "No reviews yet" when `totalReviews == 0` or the average is null. `ProductRatingSection` (Phase 7) shows average/5 + stars + count (from the detail, falling back to the list), a `RatingHistogram` computed from `GET products/{id}/reviews` (loaded by `ProductDetailScreenController.loadReviews()` after each detail/config load), the 3 latest `ReviewCard`s, "See all reviews (n)" -> `/reviews`, and "Write a review" -> `requireLogin()` -> `/writeReview` (reloads on result). Empty state keeps the Write button. Shared review components live in `lib/components/review/` (`StarRatingBar`, `StarRatingInput`, `RatingHistogram`, `ReviewCard`).
- Image arrows are 48dp targets with tooltips ("Previous image" / "Next image").
- Components: `ProductDetailHeader` (image gallery + YouTube video from `videoURL`, thumbnails, rating row), `ProductVariantSection` (configs + colours), `ProductTechnicalInfoTable` (`attributes` grouped by `group`), `ProductRatingSection`. Sticky bottom purchase bar: price (`displayPrice`, struck `originalPrice`), "Add to cart" icon (`addToCart()`) and "Buy now" (`buyNow()` = add to cart, switch to Cart tab via `TabScreenController.updatePage(3)`, `Get.back()`). Both send `{productId, sku}` of the selected colour through `CartScreenController.addToCart` and show a snackbar from the `AppException`; `buyNow` switches to the Cart tab only on success.

### Compare (Phase 8)
- `CompareController` (`lib/common/services/compare_controller.dart`, `GetxService`, `Get.put(..., permanent: true)` in `AppBinding`): in-memory `items` (`CompareTrayItem {productId, name, image, price, categoryId?}`), max 3, `add/remove/toggle/clear/contains`, `openCompare()` (needs 2+). Adding a 4th item shows the `compare.trayFull` snackbar. Category rule: when the new item and a tray item both know their root `categoryId` and differ, a dialog asks to replace the tray. Grid items have no category (`ProductSummaryResponse` has none); the compare response returns `categoryId`, which is backfilled into the tray (`updateCategory`) so later additions are checked too. The backend is the final check (400 for different categories).
- Entry points: `ProductItem(enableCompare: true)` (ProductList + Search results) shows a 48dp compare toggle with tooltip under the favourite button; long-press toggles too. PDP header row: "Specs" now scrolls to the spec table (`specsKey`); new "Compare"/"Comparing" item toggles the PDP product (with its `categoryId`). Favorite and Q&A in that row are still not wired.
- `CompareTray` (`lib/components/product/compare_tray.dart`): bottom bar shown when the tray has 1+ items: 3 slots (thumbnail with x badge, the whole 56dp slot removes; empty "+" slots), count text, a full-width row "Clear all" + "Compare now (n)" (disabled as "Add 1 more product" below 2). It is the `bottomNavigationBar` of ProductList and Search results, and sits above the PDP sticky purchase bar (`safeAreaBottom: false`; the purchase bar keeps the inset). Not shown on Home rails.
- `CompareScreen` (`/compare`, root route, `CompareScreenController`): `ProductService.compareProducts(ids)` (backend keeps the id order). 404 for an unknown id: the id named in the message is removed from the tray (`compare.productRemoved` snackbar) and the comparison reloads; 400 (count or different categories) shows `compare.errorCategory`. Switches "Highlight differences" (default on; differing rows tinted `infoBg` + dot) and "Show only differences". Pinned header with one column per product (image -> PDP, x remove, 2-line name, price, small "Add" = first in-stock SKU from `getProductDetailById` through `CartScreenController.addToCart`). Rows: Overview group (brand, rating), then attribute groups in first-seen order (`productDetail.specGroup.*` labels for key-style groups). Each row shows its label as a full-width line above the values (instead of a pinned label column); columns are at least 104dp and the table scrolls horizontally when 3 columns do not fit. Skeleton while loading, `EmptyState` error + Retry, empty state with fewer than 2 products.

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
