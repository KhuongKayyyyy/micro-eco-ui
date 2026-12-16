# 03 — Networking & API

## DioService (`lib/data/dio/dio_service.dart`)
- Singleton. `BaseOptions(baseUrl: BaseURL.dev, connectTimeout 45s, receiveTimeout 30s, headers {Accept: application/json})`.
- Interceptors: `LogInterceptor` (prints headers/bodies) → `DioInterceptor` (tokens).
- API: `get<T>({path, parameters, options, tokenType, baseUrl})`, `post/put/patch/delete<T>({path, data, parameters, ...})`, `download({url, savePath})`. Returns `response.data as T` directly (no wrapper).
- `baseUrl` is **passed per request**; empty → `BaseURL.dev`.
- `TokenType { none, access, refresh, both }` → sets `options.extra['requiresAccessToken'|'requiresRefreshToken']`.
- Error mapping (`_handleError`):
  - timeout → `TimeoutException`
  - badResponse → `ServerException(message = response.data['message'], statusCode)`
  - missing token → `TokenMissingException`
  - anything else → `NetworkException`
  (default messages are in Korean.)

```dart
abstract class BaseURL {
  static const dev = "http://34.47.125.196:3000/";
  static const prod = "https://api.studychingu.com/";
  static const address = "https://provinces.open-api.vn/api/v2";
}
```
`AppEnv.productServiceBaseUrl` = `.env PRODUCT_SERVICE_BASE_URL` (trailing `/` added automatically) or `http://localhost:8080/`.

## DioInterceptor (tokens)
- `onRequest`: if `requiresAccessToken` → header `authorization: Bearer <accessToken>`; if `requiresRefreshToken` → header `refreshToken`.
- `onError` 401: read refresh token → `POST ${BaseURL.prod}user/access-by-refresh` body `{token}` → read `response.data['result']['accessToken']` (`TokenResponseDTO {value, expiredAt}`) → save → retry the request with a new Dio. On failure → delete tokens, reject with `TokenMissingException('Token has expired.')`. (Redirect to SignIn is commented out.)
- Currently **no API uses a `TokenType` other than `none`** — all product APIs are public.

## Endpoint list (`lib/constants/api_path.dart`)
Base = product service (`AppEnv.productServiceBaseUrl`) unless stated otherwise.

| Constant | Method + path | Params | Expected response | Called from |
|---|---|---|---|---|
| `rootProductCategories` | GET `product-categories/rootCategory` | – | `List<ProductCategory>` | `ProductCategoryService.getRootProductCategories` (Home via `ProductService.getProductCategories`, Search) |
| `productCategoryById` | GET `product-categories/{id}` | – | `ProductCategory` | `ProductCategoryService.getCategoryById` (local mock fallback) |
| `productCategories` | `product-categories` | – | – | unused |
| `brands` | GET `brands` | – | `List<BrandModel>` | `BrandService.getBrands` (unused in UI) |
| `brandByCategory` | GET `brand/by-category/{category}` (**singular `brand`**) | – | `List<BrandModel>` | `BrandService.getBrandsByCategory` (Search, ProductList) |
| `brandById` | `brands/{id}` | – | – | unused |
| `productSearch` | GET `products/search` | `categoryId, brandId, minPrice, maxPrice, available, page, size, sortBy, sortDirection` + attribute keys (see below) | Spring `Page`: `{content: [...], totalElements, last}` | `ProductService.searchProduct` |
| `productHighestPrice` | GET `products/highest-price` | `categoryId?, brandId?` | a number, or an object with `maxPrice`/`highestPrice`/`value` | `ProductService.getHighestPrice` (price filter popup) |
| `productDetailById` | GET `products/{id}` | – | `ProductDetailModel` | `ProductService.getProductDetailById` |
| `productStorageVariants` | GET `products/storage-variants` | `name=<product name>` | `List<ProductDetailModel>` | `ProductService.getStorageVariantsByName` |
| `articleByCategory` | GET `articles/by-category/{categoryId}` | – | `List<ArticleModel>` | `ArticleService.getArticlesByCategory` |
| `getAllProvinces` | GET `{BaseURL.address}/p` | – | `List<ProvinceModel>` | `AddressService.getAllProvinces` |
| `provinceByCode(code)` | GET `{BaseURL.address}/p/{code}` | `depth=2` | `{..., wards: [...]}` | `AddressService.getWards` |
| `accessByRefresh` | POST `{BaseURL.prod}user/access-by-refresh` | body `{token}` | `{result: {accessToken: {value, expiredAt}}}` | interceptor |
| `refreshByRefresh` | `user/refresh-by-refresh` | – | – | unused |

### `products/search` conventions
- Spring-style, pages start at 0. **The UI always sends `page=0` and grows `size`** for "load more" (10 initially, +20 each time) → every load re-fetches the whole list.
- `sortBy=price` only when `priceSortState != none`; `sortDirection` = `asc|desc|''`.
- `available=true` only sent when "in stock only" is on.
- Attribute filters: `Map<String, List<String>>` → sent as `key=value1, value2` (joined with `", "`). Keys must match backend query param names (`ProductFilterQueryKeys`):
  `usageNeeds, chipset, operatingSystem, ram, internalStorage, specialFeatures, cameraFeatures, refreshRate, screenSize, screenType, nfc`.
  Option lists (in Vietnamese, e.g. `Chơi game`, `Snapdragon`…) are hard-coded in `_kAttributeSections` in `filter_pop_up.dart`.
- `minPrice/maxPrice` are `Decimal.toString()`; prices are VND, step 1000 (`PriceRangeFilterHelper`).

## Services: real vs mock
| Service | Status |
|---|---|
| `ProductService` | `searchProduct`, `getHighestPrice`, `getProductDetailById`, `getStorageVariantsByName` = **API**; `getProductCategories` = API + mock fallback; `getProducts(categoryId)` = **mock** (Home); `getFavoriteProducts` = mock |
| `ProductCategoryService` | API (getCategoryById falls back to mock) |
| `BrandService`, `ArticleService` | API |
| `AddressService` | provinces/wards = API; `getAddresses()` = mock (`mockAddresses`) |
| `CartService`, `OrderService`, `FaqService`, `NotificationService`, `PaymentMethodService`, `UserService` | mock + `Future.delayed` |

## Template for adding a new API
```dart
// api_path.dart
static const String productReviews = 'products/{id}/reviews';

// data/service/product_service.dart
static Future<List<ReviewModel>> getReviews(String id) async {
  final res = await Get.find<DioService>().get<List<dynamic>>(
    baseUrl: AppEnv.productServiceBaseUrl,
    path: ApiPath.productReviews.replaceAll('{id}', id),
    // tokenType: TokenType.access,   // if login is required
  );
  return res.whereType<Map<String, dynamic>>().map(ReviewModel.fromJson).toList();
}
```
Handle errors in the controller (`try/catch/finally` + an `isLoading` flag); fall back to mock data if you want the UI to survive when the backend is down.
