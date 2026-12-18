# 03 — Networking & API

## Base URLs (`lib/constants/app_env.dart`, `lib/data/dio/dio_service.dart`)
- **API gateway** (all backend services): `AppEnv.apiBaseUrl` = `.env API_GATEWAY_BASE_URL` (trailing `/` added automatically), default `http://localhost:8000/`.
- `AppEnv.productServiceBaseUrl` (`PRODUCT_SERVICE_BASE_URL`) is kept for reference but no service uses it any more.
- `BaseURL.address` (`https://provinces.open-api.vn/api/v2`) is used only by `AddressService` (public provinces API, no token).
- `BaseURL.dev` / `BaseURL.prod` are legacy defaults for requests that pass no `baseUrl`.
- All paths in `ApiPath` have **no leading slash**; the base always ends with `/`. Use `ApiPath.fill(template, {'id': value})` to replace `{placeholders}` (values are URL-encoded).

## DioService (`lib/data/dio/dio_service.dart`)
- Singleton. `BaseOptions(connectTimeout 45s, receiveTimeout 30s, headers {Accept: application/json})`.
- Interceptors: `LogInterceptor` (request headers are **not** logged, so tokens never reach the console) → `DioInterceptor`.
- API: `get<T>/post<T>/put<T>/patch<T>/delete<T>({path, data, parameters, options, tokenType, baseUrl})`, `download`. Returns `response.data as T` (successful responses are raw DTOs, no wrapper).
- `baseUrl` is passed per request. Gateway calls pass `AppEnv.apiBaseUrl`.
- Every `DioException` is converted by `_handleError` into an `AppException` (see "Error model").
- `TokenType` only affects the legacy (non-gateway) token headers; gateway calls always get the session token automatically.

## Auth session (`lib/data/auth/auth_session.dart`)
`AuthSession` is a `GetxService` registered in `main.dart` (`Get.putAsync(() async => AuthSession().init())`) before `runApp`.
- Persists in secure storage (`SecureStorageKey`: `accessToken`, `refreshToken`, `userRole`, `tokenExpiresAt`, `userId`, `guestId`) and keeps an in-memory copy. Storage helpers never log values.
- State: `accessToken`, `refreshToken`, `role` (`USER` / `ADMIN` / `GUEST`), `expiresAt`, `userId`, `guestId`.
- `bool isLoggedIn` (role USER or ADMIN), `bool isGuest`, `RxBool loggedIn` (for UI).
- `ensureSession()`: no token → `POST api/v1/auth/guest-token` → `{guestId, accessToken, expiresIn}` (role GUEST). Single-flight. Called by `SplashScreen` before opening the tabs (failures are ignored; the interceptor retries lazily).
- `saveAuth(Map)`: stores an `AuthResponse` / `TokenResponse` shaped map (missing `role` keeps the current role).
- `clear()`: logout (removes everything). `refreshTokens()`: single-flight `POST api/v1/auth/refresh-token {refreshToken}`; rotated tokens are saved.
- `expireSession()`: clear → new guest token → emit on `sessionExpired` (`Stream<SessionExpiredEvent>`, `wasLoggedIn` tells whether a signed-in user was dropped). UI can listen to show a "sign in again" prompt.
- `AuthSession` uses its own bare `Dio` (no interceptors) for guest-token/refresh, so there is no circular dependency with the interceptor.

## DioInterceptor (`lib/data/dio/dio_interceptor/dio_interceptor.dart`)
- `onRequest`: if the request base URL starts with `AppEnv.apiBaseUrl` → `Authorization: Bearer <accessToken>` (guest or user). If there is no token yet (and the path is not `api/v1/auth/*`) it awaits `ensureSession()` first. Non-gateway requests keep the legacy `requiresAccessToken` / `requiresRefreshToken` behaviour.
- `onError` 401 on a gateway call (not `api/v1/auth/*`, not already retried):
  1. If another request already rotated the token → replay with the new token.
  2. Else if the user is logged in → `refreshTokens()` (single-flight: concurrent 401s wait for the same refresh) → replay the original request once (`extra['authRetried']`).
  3. If refresh fails, or the session is a guest session → `expireSession()` and the original error is propagated.
- The old `user/access-by-refresh` flow was removed.

## Error model (`lib/data/dio/error/api_exception.dart`)
Backend errors use `ApiResponse{success:false, error: ApiError{code, message, status, path, details, fieldErrors}}`. `AppException.from(error)` / `AppException.fromDio` returns:

| Field | Meaning |
|---|---|
| `code` | backend `error.code`, or `NETWORK_ERROR`, `TIMEOUT`, `CANCELLED`, `UNKNOWN`, `HTTP_<status>` |
| `message` | localized (`tr()`) text for the user |
| `status` | HTTP status |
| `details`, `fieldErrors` | from the backend envelope |
| `serverMessage` | raw backend message (diagnostics only, do not show) |

Mapping: timeouts → `error.timeout`; connection errors → `error.network`; 401 → `error.unauthorized`; 403 → `error.forbidden`; 404 → `error.notFound`; 409 / `INSUFFICIENT_STOCK` → `error.insufficientStock`; 400/422 → `error.validation`; 5xx → `error.server`; otherwise `error.unknown`. Helpers: `isNetwork`, `isUnauthorized`, `isForbidden`, `isNotFound`, `isInsufficientStock`. Legacy classes in `error_exception_type.dart` remain only for `TokenMissingException`.

## Mock data policy
`kUseMockData` (`lib/constants/app_config.dart`, default `false`). Catalog services (product, category, brand, article) no longer return mock data on errors. Controllers expose a localized error (`loadError` / `categoriesError` / `railErrors` / `errorMessage`) and the screens show `ProductMessageState` with a "Try again" action. Set the flag to `true` only for offline UI work. Services with no backend yet (favorites, notifications, FAQ, payment cards, user, orders, `getAddresses`) are still mocks.

## Idempotency key (`lib/common/utils/idempotency_key.dart`)
`generateIdempotencyKey()` → 32 hex chars (128 bits from `Random.secure()`), for the `Idempotency-Key` header of checkout / payment calls.

## Endpoint list (`lib/constants/api_path.dart`)
Base = gateway unless stated. Implemented in the UI today are the catalog rows; the rest are defined for the next phases.

| Constant | Method + path | Used by |
|---|---|---|
| `productSearch` | GET `api/v1/products/search` | `ProductService.searchProduct` (Spring `Page`: `content`, `totalElements`, `last`) |
| `productHighestPrice` | GET `api/v1/products/highest-price` | `ProductService.getHighestPrice` (bare number) |
| `productDetailById` | GET `api/v1/products/{id}/detail` | `ProductService.getProductDetailById` |
| `productStorageVariants` | GET `api/v1/products/storage-variants?name=` | `ProductService.getStorageVariantsByName` |
| `productSuggest` | GET `api/v1/products/suggest?keyword=` -> `{suggestions: [{type: PRODUCT, id, text, thumbnail, price, listPrice, sku}]}` (max 10, case- and accent-insensitive) | `SearchService.suggestProducts` |
| `products` | GET `api/v1/products` -> `List<ProductSummaryResponse>` (not paginated) | `SearchService.loadCatalog` (5 min cache; keyword fallback only when `products/search` fails) |
| `productSearch` (keyword) | GET `api/v1/products/search?keyword&page&size&sortBy(id|name|price)&sortDirection` -> Spring `Page<ProductSummaryResponse>` (keyword matches name/description, accent-insensitive) | `SearchService.searchProducts` -> `ProductService.searchProduct(keyword:)` |
| `searchProducts` | GET `api/v1/search/products` (searchService index, kept up to date by the backend) | not used for results any more; `search/suggest` and trending keywords still come from searchService |
| `searchSuggest` / `searchTrendingKeywords` | GET `api/v1/search/suggest?keyword=` -> `{suggestions: [String]}`; GET `api/v1/search/trending-keywords` -> `{items[{keyword, hits}]}` | `SearchService.suggestKeywords` / `trendingKeywords` |
| `searchFilterMetadata` | GET `api/v1/search/filter-metadata` -> `{brands, categories, minPrice, maxPrice}` (names only) | defined, not used |
| `productById`, `productConfigs` | `api/v1/products...` | planned |
| `productCompare` | `GET api/v1/products/compare?ids=a,b` (also `ids=a&ids=b`) -> `{products: [{id, name, brandName, categoryName, price, thumbnail, averageRating, attributes: [{group, name, value}]}]}` | used (`ProductService.compareProducts`, Phase 8). No max count, no category check, unknown ids silently dropped, order not guaranteed (`findAllById`) -> the app reorders by tray order and drops missing ids from the tray. |
| `brands` / `brandById` / `brandByCategory` | GET `brand`, `brand/{id}`, `brand/by-category/{categoryId}` | `BrandService` |
| `rootProductCategories` / `productCategoryById` / `productCategories` / `productCategoriesByParent` | GET `product-categories/rootCategory`, `product-categories/{id}`, `product-categories`, `product-categories/byParent/{parentId}` | `ProductCategoryService` |
| `articleByCategory` | GET `articles/by-category/{categoryId}` | `ArticleService` |
| `auth*` | `api/v1/auth/register|login|refresh-token|guest-token|logout|forgot-password|verify-otp|reset-password` | `AuthSession` (guest-token, refresh-token); rest planned |
| `userMe*` | `api/v1/users/me` GET/PUT `{fullName, phone}` (email never sent), `/avatar` PATCH `{avatarUrl}` (non-blank), `/password` PATCH `{currentPassword, newPassword}` (204; wrong current = 400 "Current password is invalid"), `/addresses` GET/POST, `/addresses/{addressId}` PUT/DELETE (`AddressRequest {recipientName, phone, line1, ward, district, city, defaultAddress}`) | used (`UserService`, `AddressService`, `AuthService.getMe`) |
| `cart*` | `api/v1/cart[/items[/{itemId}]|/apply-voucher|/voucher|/select-shipping-address|/preview-checkout]` | cart/items/voucher in use (Phase 2); shipping address + preview planned (Phase 3) |
| `orderCheckout` | POST `api/v1/orders/checkout` (`Idempotency-Key`) | `OrderService.checkout` (Phase 3) |
| `orders` | GET `api/v1/orders` -> `List<OrderSummaryResponse {id, status, total, paymentStatus, shippingStatus}>` (no paging/date/items) | `OrderService.getOrders` (reversed = newest first) |
| `orderById` | GET `api/v1/orders/{orderId}` -> `OrderResponse {id, userId, items[{productId, sku, productName, quantity, unitPrice, lineTotal, thumbnail, variantLabel}], subtotal, shippingFee, discount, total, shippingAddressId, paymentMethod, status, paymentStatus, shippingStatus, timeline[{status, message, at}], note, trackingCode, shippingProvider, createdAt, updatedAt}`. Cancel only from PENDING_PAYMENT/PAID, confirm-received only from SHIPPING, else 409 `INVALID_ORDER_STATE` | `OrderService.getOrderDetail` |
| `shippingTracking` | GET `api/v1/shipping/tracking/{trackingCode}` -> `{orderId, trackingCode, provider, status, eta, events[{status, message, at}]}` | `ShippingService.track` (`ShipmentTrackingSheet`) |
| `orderTimeline` | GET `api/v1/orders/{orderId}/timeline` -> `{orderId, events[{status, message, at}]}` | `OrderService.getTimeline` (detail screen uses `OrderResponse.timeline`) |
| `orderCancel` / `orderConfirmReceived` | POST `api/v1/orders/{orderId}/cancel` / `confirm-received` -> 204 (no state check in BE) | `OrderService.cancel` / `confirmReceived` |
| `shipping*`, `payment*` | `api/v1/shipping/...`, `api/v1/payments/...` | see checkout phases |
| `productReviews`, `reviews`, `reviewById`, `reviewVoteHelpful`, `reviewReport` | `GET api/v1/products/{productId}/reviews` (public; APPROVED plus the caller's own, newest first; optional `rating`, `withImages`, `paged=true&page&size` -> `{items, page, size, totalElements, totalPages, hasNext}`; UI uses the plain list), `POST api/v1/reviews` (USER; `{productId, rating 1-5, title?, content? (empty or 15-2000), images? (max 5 http(s))}`, APPROVED at once, `verifiedPurchase` set by the server, 409 when the user already reviewed the product), `PUT/DELETE api/v1/reviews/{reviewId}` (author only; not used by the UI yet), `POST .../vote-helpful` (once per user, repeat = 200 unchanged), `POST .../report` (body `{reason: SPAM|OFFENSIVE|INCORRECT|OTHER, text?}`, once per user, hidden after 3 reports). Responses carry `authorName` | `ReviewService` |
| `getAllProvinces`, `provinceByCode` | `{BaseURL.address}/p`, `/p/{code}` | `AddressService` |

### Known backend mismatches
- Brand, category and article controllers have **no `/api/v1` prefix** (`brand`, `product-categories`, `articles`); the gateway routes them as they are.
- `docs/ai-context/02-endpoints.md` lists `/api/v1/brands/**` as public, but the controller path is `/brand`.
- `ProductSummaryResponse` is `{id, image, name, price, description}`: no rating, discount or brand, so product cards show no rating and no discount badge for real data.
- Search `size` is capped at 100; the list screen stops "load more" at 100 items (a real `page` parameter is needed for more).
- `products/search` accepts `keyword` (case- and accent-insensitive, name and description) since 2026-12-18 and is the keyword results path.
- searchService reads `search_documents`, filled only by the internal `POST /internal/v1/search/index/products` (no caller in productService), so `search/*` may return empty data. The UI falls back to productService (`products/suggest`, `GET products`).

### `products/search` conventions
- Spring-style, pages start at 0. **The UI always sends `page=0` and grows `size`** for "load more" (10 initially, +20 each time, max 100).
- `sortBy=price` only when `priceSortState != none`; `sortDirection` = `asc|desc|''`.
- `available=true` only sent when "in stock only" is on.
- Attribute filters: `Map<String, List<String>>` → sent as `key=value1, value2` (joined with `", "`). Keys match `ProductFilterQueryKeys`. Option lists are hard-coded backend values in `filter_pop_up.dart`.
- `minPrice/maxPrice` are `Decimal.toString()`; prices are VND.

## Template for adding a new API
```dart
// api_path.dart
static const String something = 'api/v1/something/{id}';

// data/service/something_service.dart
static Future<SomethingModel> get(String id) async {
  final res = await Get.find<DioService>().get<Map<String, dynamic>>(
    baseUrl: AppEnv.apiBaseUrl,
    path: ApiPath.fill(ApiPath.something, {'id': id}),
  );
  return SomethingModel.fromJson(res);
}
```
The token is added by the interceptor. In the controller use `try/catch`, store `AppException.from(e).message` in an error field and render `ProductMessageState` (message + retry).
