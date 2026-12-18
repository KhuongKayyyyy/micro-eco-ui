# 09 - Plan: backend integration and missing screens

## Plan status: all phases done (2026-12-18)
Phases 0-9 are implemented in code (Phase 5 last, 2026-12-18). Every phase still needs a build + emulator pass by the user.

### Contract update (2026-12-18): resolved backend gaps, UI updated
The micro-eco-be rollout of 2026-12-18 closed most gaps; the UI now follows the new contract (code done, not yet built or run on a device):
- Cart: `PUT items/{id}` quantity optional; voucher recomputed on every write (UI no longer re-applies it); live `availableQuantity`/`inStock` (cart shows "Only n left" and caps the stepper); `CART_LOCKED` 409 mapped to `error.cartLocked`; guest cart merged by `cart/merge-from-guest` (USER) after sign-in.
- Checkout / payment: 409 `INSUFFICIENT_RESOURCE` details `[{sku, requested, available}]` shown per line; payment confirm sets `paymentStatus` PAID (FAILED on error, shown on the success screen); fee and ETA per provider (GHN/GHTK/VNP) and urban district, shown on each provider tile; `note` (max 500) and `shippingProvider` sent at checkout; backend clears purchased cart lines (UI DELETE loop removed).
- Orders: list newest first with `createdAt`, `itemCount`, `firstItem` (card shows date, thumbnail, name, "+n products"); detail has `note`, `trackingCode`, `shippingProvider`, `createdAt`/`updatedAt`, item `thumbnail`/`variantLabel`; COD creates the shipment at checkout; tracking sheet (`shipping/tracking/{code}`) built; cancel / confirm-received state checks return 409 `INVALID_ORDER_STATE` (mapped, detail reloads).
- Search: `products/search?keyword=` (accent-insensitive) is the main results path with server sort/paging; client catalog match kept only as a fallback when that call fails; `products/suggest` returns price/listPrice/sku (catalog price lookup removed).
- Reviews: published at once (APPROVED); `verifiedPurchase` decided by the server; one review per user per product (409 -> "You already reviewed this product"); content empty or 15-2000; `authorName` shown; vote/report once per user; report body `{reason: SPAM|OFFENSIVE|INCORRECT|OTHER}`; public list APPROVED only.
- Compare: 2-3 ids of the same root category (400 -> `compare.errorCategory`), id order kept, unknown id 404 (removed from the tray, then reload); `categoryId` and `listPrice` returned and backfilled into the tray.
- PDP: warranty read from attributes.
- Account: avatar removable (`DELETE users/me/avatar`); password rule 8+ chars with a letter and a digit (sign up, reset, change); change password revokes refresh tokens (UI signs out and opens Sign in); address `type` HOME/OFFICE/OTHER restored; create validates recipient, VN phone, line1, city; the default flag cannot be cleared on the default address (switch stays locked); `PUT users/me` validates email/phone.

Still open:
- `cart/preview-checkout` `shippingFee` is still a fixed mock; the UI shows the per-provider estimate instead.
- No user API for wishlist, user notifications, FAQ, saved cards, banners, installment (section 6).
- The legacy guest-cart / merge-to-user endpoint still exists next to `merge-from-guest`.
- Reviews list loads the full list (server `rating`/`withImages`/`paged` filters exist but the UI filters locally so the summary and chip counts stay exact).
- Not verified on a device: all of the above.

History: drafted 2026-12-17, approved with the decisions in section 7.

(`lib/data/service/*`, `lib/screens/*`), CellphoneS mobile web (benchmark, see 07 and screenshots in `docs_assets/`).

## 1. Current gap (UI vs backend)

| Area | UI today | Backend available | Gap |
|---|---|---|---|
| Base URL | `.env PRODUCT_SERVICE_BASE_URL=http://localhost:8080/`, paths `products/search`, `brands` | Gateway `http://localhost:8000`, paths `/api/v1/products/...`, `/brand`, `/product-categories`, `/articles` | **Paths do not match** (`products/search` -> real path is `api/v1/products/search`; `brands` -> `brand`). Probably why the app always falls back to mock. |
| Auth | Sign in does not call API; Sign up empty; OTP/reset fake; refresh path `user/access-by-refresh` (old) | `/api/v1/auth/register|login|refresh-token|guest-token|logout|forgot-password|verify-otp|reset-password` (JWT 15 min / refresh 7 days, rotation) | Everything |
| Guest session | none | `POST /api/v1/auth/guest-token` (30 days, role GUEST, cart allowed) | Guest token on first launch (like CellphoneS) |
| Cart | mock, `$` prices, merge by product id | `/api/v1/cart` (items with `sku`, `selected`, `inStock`, voucher, select address, preview-checkout), guest-cart merge | Full rewrite of service + model, VND |
| Checkout | **missing** | `GET /cart/preview-checkout`, `POST /orders/checkout` (Idempotency-Key), `/payments/intents` + `/confirm`, `/shipping/fee-estimate`, `/shipping/providers` | New screens |
| Orders | mock 101 demo orders | `/api/v1/orders`, `/{id}`, `/{id}/timeline`, `/{id}/cancel`, `/{id}/confirm-received`, `/shipping/tracking/{code}` | Real list + new detail/timeline screen |
| Profile / address | mock | `/api/v1/users/me` GET/PUT, `/avatar`, `/password`, `/addresses` CRUD (`recipientName, phone, line1, ward, district, city, defaultAddress`) | Wire + change-password screen |
| Search | Search tab = category/brand browser only | `/api/v1/search/suggest`, `/trending-keywords`, `/products`, `/filter-metadata`, `/api/v1/products/suggest` | New search overlay + results screen |
| Reviews | static data on PDP | `GET /api/v1/products/{id}/reviews`, `POST /reviews`, `vote-helpful`, `report`; PDP detail has `averageRating/totalReviews` | Real section + all-reviews + write-review screens |
| Compare | missing | `GET /api/v1/products/compare?ids=a,b` | Compare tray + compare screen |
| PDP | storage label parsed by regex; colour price parsed from text | `/products/{id}/detail` returns `configs[] {productId, configName, price, selected}`, `variants[] {sku, color, price, listPrice, image, stockQuantity}` | Use configs/variants directly, add-to-cart by `sku`, stock label |
| Favorites, notifications, FAQ, saved cards, banners | mock | **no user-facing API** | Keep mock/local (see section 6) |

## 2. Benchmark (CellphoneS mobile, 412px viewport)

| Screen | What we copy | Screenshot |
|---|---|---|
| Search overlay | Red header with back + input + clear + cart; blocks "Co phai ban muon tim" (keyword chips), "Danh muc goi y" (2-column category tiles with image), "San pham goi y" (row: thumb, name, red price, struck list price) | `cps_m_search_suggest.png` |
| Cart (empty / filled) | Tabs, empty state illustration + "Xem them san pham"; filled: select-all checkbox, item row with checkbox / thumb / name / variant / price / qty stepper / delete, voucher row, sticky footer "Tam tinh" + "Mua ngay (n)" | inspected, not saved |
| PDP sticky bar | Price row (struck list + red sale), call icon, "Tra gop 0%" outline, "Mua ngay" filled red, add-to-cart icon (already done in P1) | `cps_m_pdp_reviews_2.png` |
| Reviews | Avatar initial circle, name, 5 stars + label (Tuyet voi / Tot...), attribute chips (Hieu nang, Pin, Camera), text, "posted x months ago"; summary block with average + star histogram + filter chips (Tat ca, Co hinh anh, 5 sao...) | `cps_m_compare.png` (review list) |
| Checkout (behind login, from benchmark knowledge) | 2-step header "1 Thong tin / 2 Thanh toan"; step 1: item summary, customer info, delivery (ship to address / pick up), address picker, note; step 2: voucher, payment method list (COD, bank transfer, card...), price summary, sticky "Thanh toan" | not captured (needs login) |
| Order history (Smember) | Status tabs, order card (code, date, status pill, first item + "+n products", total), detail with timeline + actions | not captured (needs login) |

## 3. Phases

Each phase = 1 commit (message shown before commit), `dart analyze` + `flutter test` + `flutter build apk --debug` must pass.
All rules from 06 apply: ASCII-only Dart, `tr()` keys in en.json + vi.json, tokens (`context.appColors/appText`, AppMotion),
48dp targets + tooltips, no new packages, no `.env`/pubspec change without approval.

### Phase 0 - Networking foundation (prerequisite for all)
**Status: DONE (code written, not yet built/tested by the agent).** See `03_networking_api.md` for the final design (gateway base URL, `ApiPath`, `AuthSession`, interceptor single-flight refresh, `AppException`, `kUseMockData`, idempotency key).
- `.env`: add `API_GATEWAY_BASE_URL=http://localhost:8000/` (**needs your approval to edit .env**); `AppEnv.apiBaseUrl`; device: `adb reverse tcp:8000 tcp:8000`.
- `ApiPath` rewritten per service: `api/v1/products/...`, `brand`, `product-categories`, `articles`, `api/v1/auth/...`, `api/v1/cart...`, `api/v1/orders...`, `api/v1/users/me...`, `api/v1/search/...`, `api/v1/shipping/...`, `api/v1/payments/...`, `api/v1/products/{id}/reviews`.
- `lib/data/auth/auth_session.dart` (GetxService): holds access/refresh/role/expiresAt in secure storage; `ensureSession()` -> guest token on first launch; `isLoggedIn` (role USER/ADMIN) vs guest.
- `DioInterceptor`: attach `Bearer` to every gateway call (guest or user); on 401 call `api/v1/auth/refresh-token` once (single-flight lock, rotation), retry; refresh fails -> clear session -> new guest token -> event to show sign-in.
- `ApiError` parser for the shared error envelope (`ApiResponse.error(ApiError)`: code, message) -> `AppException` with localized fallback (`error.network`, `error.server`, `error.unauthorized`, `error.insufficientStock`).
- `idempotency_key.dart` (Random.secure 128-bit hex, no uuid package).
- Remove mock fallbacks that hide errors on product/category/brand (keep mock only behind a `kUseMockData` debug flag).

### Phase 1 - Authentication (real)
**Status: DONE (code written, not yet built/tested by the agent).** See `04_features_screens.md` (Startup & Auth, Account). BE mapping: login 401 `UNAUTHORIZED` ("Invalid credentials" / "Account is not active"), register 409 `CONFLICT`, OTP errors 400 `VALIDATION_ERROR` ("OTP is invalid" / "OTP has expired"), forgot-password unknown email 404. The guest cart merge on login is done in Phase 2 (`CartMergeHelper`).
- SignIn -> `POST auth/login`; then `POST guest-cart/merge-to-user` if a guest cart exists (verify in cartService how a GUEST-JWT cart is merged - open question Q3).
- **SignUp screen (new UI)**: full name, email, phone, password + confirm, terms checkbox, strength hint; `POST auth/register` -> auto login.
- Forgot password -> `auth/forgot-password`; OTP -> `auth/verify-otp` (check OTP length in BE; UI has 4 boxes); reset -> `auth/reset-password`.
- Logout -> `auth/logout` + clear session + new guest token; logout dialog text via `tr()` (fixes leftover).
- Auth guard helper `requireLogin()` used by Checkout, Orders, Profile, Write review: opens SignIn as a sheet/route and resumes.
- Account tab header: guest state "Dang nhap / Dang ky" banner (Smember style) vs user card (avatar, name, phone).

### Phase 2 - Cart (real, CellphoneS layout)
**Status: DONE (code written, not yet built/tested by the agent).** See `04_features_screens.md` (Cart). Guest cart merge (Q3) is implemented client side in `CartMergeHelper`. BE findings (verified in cartService):
- `PUT items/{id}` requires `quantity` (`@NotNull @Min(1)`) even when only toggling `selected`; the client always sends both.
- `subtotal` counts only **selected** items; `total = subtotal - voucherDiscount`. `voucherDiscount` is stored when the voucher is applied and is NOT recomputed on selection/quantity changes, so the client re-applies the voucher after each write and clamps `total >= 0`.
- `inStock = selected && unitPrice != null` (not real stock), so the UI ignores it and treats `unitPrice <= 0` as sold out. `totalItems` = number of lines, not units.
- Vouchers: code starting `SAVE` = 10% of selected subtotal, starting `WELCOME` = flat 50000 VND (case-sensitive); anything else / blank -> 400 "Voucher code is required/invalid".
- The global exception handler turns `ResponseStatusException`, locked cart, item/cart not found into **500 INTERNAL_ERROR**, so the client maps 400/500 on apply-voucher to `cart.voucherInvalid`. Unknown SKU on add -> 404 NOT_FOUND; SKU not belonging to productId -> 400; product-service failure -> 502.
- Add merges by SKU (increments quantity), new lines are `selected=true`. `DELETE` item/items/voucher return 204, so the client re-GETs the cart.
- The guest cart stays orphaned in the BE after login (cannot be deleted with the guest token).
- `CartService` -> `GET/POST/PUT/DELETE api/v1/cart...`; new `CartModel`/`CartItemModel` from `CartResponse` (`itemId, productId, sku, productName, thumbnail, unitPrice, quantity, lineTotal, selected, inStock`), totals from server (`subtotal, voucherDiscount, total`).
- UI: select-all + per-item checkbox (`PUT items/{id} {quantity, selected}`), qty stepper with optimistic update + rollback, swipe/delete with undo snackbar, out-of-stock row greyed with label, voucher field (`apply-voucher` / remove), empty state (illustration + "Xem them san pham" -> Home), sticky footer "Tam tinh" + "Mua ngay (n)" (shows a "coming soon" snackbar until Phase 3).
- PDP `addToCart` / `buyNow` send `{productId, sku}` of the selected colour variant; cart badge = `totalItems`.
- VND everywhere through `formatPrice` (fixes `$` leftover).

### Phase 3 - Checkout (new screens)
- Route `/checkout` -> `CheckoutScreen` with 2-step header (Info -> Payment), `CheckoutController`.
  - Step 1 Info: item summary (collapsible), customer info (from `users/me`), address card -> `AddressPickerSheet` (from `users/me/addresses`, add new) -> `POST cart/select-shipping-address`; shipping provider list (`shipping/providers`) + fee (`shipping/fee-estimate`); note.
  - Step 2 Payment: voucher row, payment method list (COD, simulated card/e-wallet), summary from `cart/preview-checkout` (subtotal, discount, shipping, total), terms text, sticky "Dat hang".
- Place order: `POST orders/checkout` with `Idempotency-Key` (kept for retries of the same attempt); 409 insufficient stock -> dialog listing SKUs + back to cart; online method -> `payments/intents` + `/confirm`.
- Route `/orderSuccess` -> `OrderSuccessScreen` (check icon, order code, total, "Xem don hang" / "Tiep tuc mua sam"); cart refreshed.
- Note: BE does not clear the cart after checkout (known issue) -> UI removes purchased items (`DELETE cart/items/{id}`) after success (open question Q4).
- Status: DONE (2026-12-17). Backend findings (verified in code):
  - `CheckoutRequest.paymentMethod` is a free string (no enum validation); the UI sends `COD` / `ONLINE`.
  - Insufficient stock returns 409 with error code `INSUFFICIENT_RESOURCE`; the failing SKUs are only in the message text ("Insufficient stock for SKUs: ...").
  - Payment intent confirm does not update the order `paymentStatus` (no call to the order internal payment-status endpoint), so online orders stay `PENDING_PAYMENT` / `PENDING`.
  - `shipping/fee-estimate` ignores provider and district; only `province` = `Hanoi` or `HCMC` gets the low location fee (5000), every other province pays 12000.
  - `cart/preview-checkout` returns a placeholder `shippingAddress`; the UI resolves the address itself from `users/me/addresses`.
  - The order has no note field; the checkout note is not sent.

### Phase 4 - Orders
- Status: DONE (2026-12-17).
- `OrderService.getOrders/getOrderDetail/getTimeline/cancel/confirmReceived` (real API, mock list and 101 demo orders removed). Models in `lib/model/order/order.dart` (`OrderSummary`, `OrderDetail`, `OrderItem`, `OrderTimelineEvent`, `OrderStatus`).
- `MyOrderScreen`: tabs All / Pending payment (PENDING_PAYMENT) / Processing (PAID, PACKING) / Shipping (SHIPPING) / Delivered (DELIVERED) / Cancelled (CANCELED) / Refund (REFUND_PENDING, REFUNDED), client-side filter of one list, count per tab, pull to refresh, skeleton, empty state per tab, error + retry.
- `OrderCard` (`lib/components/order/order_component.dart`): short code (first 8 chars of the UUID, uppercase), `StatusPill`, payment status, total. No date / first item because the list has none.
- Route `/orderDetail` -> `OrderDetailScreen`: status header (big pill + hint, full id with copy), `TimelineStepper` (from `OrderResponse.timeline`, newest first), shipping address (resolved from `users/me/addresses`, fallback text), items, `PriceSummaryCard`, payment method + status, bottom actions. Order success "View order" opens this screen on the Account tab.
- Actions: Cancel (confirm dialog; UI shows it only for PENDING_PAYMENT/PAID), Confirm received (SHIPPING only), Buy again (`CartService.addItem` per line, then Cart tab), Write review (DELIVERED, opens `/writeReview` since Phase 7). After an action the detail and the list are refreshed.
- Backend findings (verified in `OrderService.java`, `ShippingService.java`):
  - `OrderSummaryResponse` is still `{id, status, total, paymentStatus, shippingStatus}` (no date, no items, no paging); `findByUserId` order is insertion order, the UI reverses it (newest first).
  - `OrderResponse` has no `createdAt`/`updatedAt` and no tracking code; `OrderItemRecord` = `{productId, sku, productName, quantity, unitPrice, lineTotal}` (no thumbnail, no variant label).
  - `cancel` has no state check (cancels even SHIPPING/DELIVERED orders); `confirm-received` has no state check either (sets DELIVERED from any state). Both return 204. The UI restricts the buttons.
  - `PaymentStatus` = PENDING, AUTHORIZED, PAID, FAILED, REFUNDED.
  - Timeline `at` is a `LocalDateTime` without zone; the UI shows it as local time.
  - Shipment creation is not triggered after checkout and the order exposes no tracking code, so the tracking sheet (`shipping/tracking/{code}`) is not built.

### Phase 5 - Account (DONE 2026-12-18, not yet built/tested on device)
- MyDetail: `GET/PUT users/me` (fullName, phone; email read-only), save button with validation; avatar `PATCH users/me/avatar` by URL (no image_picker package -> open question Q5).
- **ChangePasswordScreen (new)**: current / new / confirm, `PATCH users/me/password`.
- AddressBook + AddAddress: real CRUD; map picker result province -> `city`, ward -> `ward`, `district` = "" ; `defaultAddress`; edit (currently empty) + delete with confirm.
- Done: `UserService` real (`getMe`, `updateMe`, `updateAvatar`, `changePassword`; mock `getUserDetail` + `UserDetail` model removed). Saves push the new profile into `AccountScreenController.profile` (Account header). `AddressService.updateMyAddress/deleteMyAddress` added, mock `getAddresses` removed. Shared `FormValidators` (`lib/common/utils/form_validators.dart`: VN phone, http(s) URL, password strength) and `PasswordStrengthHint` (`auth_widgets.dart`) reused by Sign up and Change password. New route `/changePassword`. Account menu has "Change password" (behind `requireLogin()`); Payment methods, Notification settings, FAQs, Help center unchanged (still mock). Keys under `account.*`, `myDetail.*`, `changePassword.*`, `addressBook.*`.
- `AddAddressScreen` saves on the backend itself (POST, or PUT in edit mode with the `UserAddressModel` argument) and returns the saved model with `Get.back(result:)`; the checkout `addAddress()` no longer posts, it only reloads and selects. Address type (home/office) and the non-functional quick-paste card were dropped (BE has no field).
- BE findings (userService `UserController`, `UserService`):
  - `UserMeResponse` = `{id, email, fullName, phone, avatarUrl, status, addresses[]}`; no date of birth / gender (removed from the UI).
  - `UpdateMeRequest {email, fullName, phone}` has no validation; null fields are skipped; `email` is accepted (409 if taken) but not format-checked. The UI never sends it.
  - `PATCH avatar` needs a non-blank `avatarUrl` (`@NotBlank`), so "Remove avatar" is not possible; no URL validation on the BE.
  - `PATCH password`: wrong current -> 400 `VALIDATION_ERROR` "Current password is invalid" (mapped to `changePassword.error.wrongCurrent`, inline). No password rule on the BE. The Swagger text says refresh tokens are revoked but the code does not revoke them; the user stays signed in.
  - Addresses: `AddressRequest` has no validation. POST: first address is always default; `defaultAddress=true` clears the others. PUT: partial (null skipped); only `true` changes the flag, `false` never clears it (UI locks the switch on the current default). DELETE of the default promotes the first remaining address; the UI reloads after every write.

### Phase 6 - Search (CellphoneS overlay) (DONE 2026-12-18)
- Home/Search search bar opens `SearchOverlayScreen` (new route `/search`): input with 300 ms debounce;
  - empty input: recent searches (local, max 10, clear all) + trending keywords chips (`search/trending-keywords`).
  - typing: "Co phai ban muon tim" chips (`search/suggest`), "Danh muc goi y" tiles (root/sub categories matching keyword, client side), "San pham goi y" rows (`products/suggest`, max 10, tap -> PDP).
- Submit -> `SearchResultsScreen` (new): reuse ProductList grid + sticky filter bar; data from `products/search?keyword=` (verify param name in `ProductFilterRequest`) or `search/products`; facets from `search/filter-metadata`; empty-result state with suggestions.
- Done: `SearchOverlayScreen`/`SearchOverlayController` (`/search`, root navigator, fade-in), `SearchResultsScreen`/`SearchResultsController` (`/searchResults`, argument = keyword), `SearchService` (`lib/data/service/search_service.dart`), `RecentSearchStore` (shared_preferences key `RECENT_SEARCHES`), shared `KeywordChip`, `SearchCategoryTile`, `SuggestProductRow` (`lib/components/search/search_widgets.dart`). `GlobalSearchBar` got a read-only `onTap` mode used by Home and the Search tab. `ProductListPage.productGridDelegate` is now public and reused by the results grid. Keys under `search.*`.
- BE findings (verified in code 2026-12-18):
  - `GET api/v1/products/search` (`ProductFilterRequest`) has **no keyword/name parameter** (only categoryId, brandId, available, attribute filters, minPrice/maxPrice, page, size 1..100, sortBy in id|name|price, sortDirection asc|desc). It cannot serve keyword results.
  - `GET api/v1/products/suggest?keyword=` -> `{suggestions: [{type: "PRODUCT", id, text, thumbnail}]}`, max 10, case-insensitive regex on name, **no price**. The overlay fills prices from `GET api/v1/products` (summary list, cached 5 min).
  - searchService (`search/products`, `search/suggest`, `search/trending-keywords`, `search/filter-metadata`) reads `search_documents`, which is only filled by the internal `POST /internal/v1/search/index/products` (nothing in productService calls it; `reindex/full` only counts). Expect empty results until indexing exists. `search/products` takes `keyword, brandId, categoryId, minPrice, maxPrice, sortBy (price|name, default updatedAt), sortDirection, page, size` and returns `{items:[{productId,name,brandName,categoryName,thumbnail,price}], total, page, size}`; it also increments `keyword_hits` (trending) on each search.
  - App behaviour: results use `search/products` first; when page 0 has no hit (or the service is down) they fall back to an accent-insensitive token match on `GET api/v1/products`, sorted/paged on the client (Newest = ObjectId desc). "Did you mean" = `search/suggest` merged with product-suggest names. Trending block hides when empty. Filter metadata not used yet.
  - Could not confirm the live index content (Mongo connector timed out); verify on the emulator.
- Not done: ProductList filter bar/facets on results (BE has no keyword filter on `products/search`).

### Phase 7 - Reviews (DONE 2026-12-18, not yet built/tested on device)
- PDP `ProductRatingSection` real: average + star histogram + 2-3 latest reviews + "Xem tat ca danh gia".
- `ReviewListScreen` (new): filter chips (All, 5..1 star, with photos if BE supports), paging, helpful vote, report (sheet with reasons).
- `WriteReviewScreen` (new, logged in + delivered order): stars with labels, attribute chips, text (min length), submit `POST reviews`; 403/verify-purchase error message.
- Done: `ReviewService` + `ReviewModel`/`ReviewStats`, components `StarRatingBar`, `StarRatingInput`, `RatingHistogram`, `ReviewCard`, routes `/reviews` + `/writeReview`, PDP section, Order detail Write review (picker when several products), 50 `review.*` keys (en/vi).
- BE findings (reviewService `ReviewController`, `ReviewService`, `ReviewRecord`):
  - `ReviewResponse` = `{id, productId, userId, rating, title, content, images[], helpfulCount, reportCount, status, verifiedPurchase, createdAt, updatedAt}`; no user name, no attributes, no orderId.
  - Product list is unpaginated and filters out only REJECTED, so PENDING and REPORTED reviews are public (UI tags PENDING as "Awaiting approval").
  - `POST reviews` validates only `productId` not blank and `rating` 1-5 (content optional, no length rule; UI enforces 15 chars). Always PENDING. It does NOT call verify-purchase; `verifiedPurchase` is trusted from the client (UI sends true only from an order). No 403 for non-buyers today; the UI still maps 403 to "You can review after buying this product".
  - Internal `verify-purchase` only checks whether the user already has a review for the product (not orders) - looks like a BE bug.
  - `vote-helpful` / `report`: no body, no per-user dedupe (UI: once per app session); report has no reason field and moves the review to REPORTED.
  - `rating-summary` (used for detail `averageRating/totalReviews`) counts every status incl. REJECTED, so it can differ from the client histogram.
- Not done: edit/delete own review, My reviews screen, image upload (BE takes image URLs only).

### Phase 8 - Compare (DONE 2026-12-18)
- "So sanh" button on PDP + checkbox on ProductItem long-press -> `CompareTray` (floating bottom bar, up to 3 thumbnails, "So sanh ngay", clear).
- `CompareScreen` (new): sticky product header columns, spec rows grouped (`productDetail.specGroup.*`), "highlight differences" toggle; `GET products/compare?ids=`.
- Done: `CompareController` (app-wide, in memory, max 3, same-root-category rule with replace dialog), compare toggle + long-press on `ProductItem` (ProductList, Search results), PDP header "Compare" + "Specs" scroll, `CompareTray` on ProductList / Search results / above the PDP purchase bar, `/compare` `CompareScreen` (highlight + only-differences switches, Add to cart with first in-stock SKU), 31 `compare.*` keys.
- BE findings (productService `ProductController.compare` -> `ProductServiceImpl.compare`): `@RequestParam List<String> ids` accepts `ids=a,b` and `ids=a&ids=b`; response `{products: [{id, name, brandName, categoryName, price, thumbnail, averageRating, attributes[{group,name,value}]}]}` (no `categoryId`, no SKUs, no list price). No max count and no same-category check (enforced in the app). Uses `repository.findAllById`, so unknown ids are dropped silently and the order is not guaranteed. Brand/category fall back to "Unknown" when missing. `averageRating` comes from reviewService per product (null when down). `ProductSummaryResponse` (grids) has no category, so the category rule only applies when the PDP adds the item.

### Phase 9 - PDP data cleanup (DONE 2026-12-17)
- Storage options from `configs[]` (no regex), colour tiles from `variants[]` with real `price/listPrice/stockQuantity`; "Con hang / Het hang / Chi con n" label; disable buy when stock 0; `averageRating/totalReviews` in header.
- Done: model rewritten for `ProductDetailResponse`; `storage-variants` call + regex + price-from-text parsing removed; price/list price/discount badge/stock label/warranty chip per selected SKU; out-of-stock disables Add to cart / Buy now; mock rating data removed (header + `ProductRatingSection`, empty state, TODO(phase-7)).
- BE findings (productService `ProductServiceImpl.getDetailById`): `configs` = products with the same `groupKey` sorted by price (just the product itself when no groupKey); `warrantyMonths` is hard-coded to 12; `salePrice` = product `price`, `discountPercent` = (list - sale) / list * 100 with 2 decimals; SKU `stockQuantity` = inventory `availableQuantity` (0 when the SKU is missing, null when inventoryService is down); product `stockQuantity` = sum of SKU stock; `averageRating/totalReviews` come from reviewService internal `rating-summary` (null / 0 when down). Public `GET api/v1/products/{productId}/reviews` returns an unpaginated `List<ReviewResponse>` (Phase 7).

## 4. New screens / components summary

New routes: `/signUp` (rebuild), `/checkout`, `/orderSuccess`, `/orderDetail`, `/changePassword`, `/search`, `/searchResults`, `/reviews`, `/writeReview`, `/compare`.
New shared components: `AuthGuard`, `StepHeader`, `AddressPickerSheet`, `PaymentMethodTile`, `PriceSummaryCard`, `StatusPill`, `TimelineStepper`, `QuantityStepper`, `EmptyState`, `KeywordChip`, `SuggestProductRow`, `StarRatingBar`, `ReviewCard`, `CompareTray`.
Estimated new translation keys: ~180 (both en/vi).

## 5. Order and size

| Phase | Depends on | Size |
|---|---|---|
| 0 Networking | - | M |
| 1 Auth | 0 | M |
| 2 Cart | 0 (1 for merge) | M |
| 3 Checkout | 1, 2 | L |
| 4 Orders | 1, 3 | M |
| 5 Account | 1 | S-M |
| 6 Search | 0 | M |
| 7 Reviews | 1 | M |
| 8 Compare | 0 | S-M |
| 9 PDP cleanup | 0 | S |

Recommended order: 0 -> 1 -> 2 -> 3 -> 4 (core purchase flow), then 9 -> 6 -> 7 -> 8 -> 5.

## 6. Out of scope / backend requests
No user API exists for: wishlist/favorites (keep local storage), user notifications (BE has only internal send + admin templates -> keep mock), FAQ, saved payment cards, home banners/promotions, installment ("Tra gop 0%"). Admin endpoints are not used by the mobile app.

## 7. Open questions (need answers before coding)

### Decisions (2026-12-17)
- Q1 approved: `.env` gets `API_GATEWAY_BASE_URL=http://localhost:8000/`; every backend call goes through the gateway.
- Q2: first batch = Phases 0-4, one commit per phase. Q5: avatar by URL only. Q6: COD + simulated online. Q7: Copilot codes, Quick reviews/builds/tests via Edit Shell Agent.
- Q3 resolved from code: a GUEST JWT has `sub=GUEST_<uuid>`, so `/api/v1/cart` works for guests keyed by that id, but
  `guest-cart/merge-to-user` merges carts found by `cartToken` (`findByGuestToken`), a different cart. So the UI uses
  `/api/v1/cart` for guests and merges client side on login: read guest cart items before switching tokens, log in,
  re-add each `{productId, sku, quantity}` to the user cart, then drop the guest session.
- Q4: UI removes purchased items from the cart after a successful checkout (BE does not).
- Found in BE code: OTP is 6 digits (`UserService.generateOtp`) -> OTP screen needs 6 boxes, not 4.
  `GET /api/v1/orders` returns an unpaginated `List<OrderSummaryResponse {id, status, total, paymentStatus, shippingStatus}>`
  (no date, no items) -> order card shows code/status/total; detail screen loads `GET /orders/{id}`. Shipping fee
  estimate takes `weight`, `province`, `district`.

- Q1. OK to edit `.env` (add `API_GATEWAY_BASE_URL`) and route every call through the gateway :8000?
- Q2. Phase order and scope above OK? Which phases in the first batch?
- Q3. Guest cart: use GUEST JWT + `/api/v1/cart` (simplest) and merge on login - to be verified in cartService code before Phase 1.
- Q4. After checkout the UI deletes purchased cart items (BE does not) - OK, or fix in BE?
- Q5. Avatar: URL only (no new package) or allow adding `image_picker`?
- Q6. Payment methods to show: COD + simulated online (intent/confirm), others hidden?
- Q7. Who codes: Copilot agent per phase (I review + build + test), or me directly?
