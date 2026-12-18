# 05 — Data models (`lib/model/`)

Lists the JSON keys the client reads — this is the **contract with the backend**. Newer models (product/article/category) parse defensively (`?.toString() ?? ''`); older models (brand, cart, card, order) use hard casts → missing/null fields from the backend will crash.

## Product
### `ProductModel` (list item / search `content[]`)
| Field | JSON key | Notes |
|---|---|---|
| id | `id` → `_id` → `productId` → `product_id` → `uuid` → `product.id` → `product._id` | first non-empty value wins |
| name, description, image | `name`, `description`, `image` | |
| price | `price` | num or string |
| discountPrice | `discountPrice` | ≤0 → equals `price` |
| rating, reviewsCount | `rating`, `reviewsCount` | |
| category, brand | `category`, `brand` | **strings** (not objects) |
`ProductModel.mockProducts` — 5 sample products (iPhone 14 Pro, Galaxy Watch 5, Sony XM5, Dell XPS 13, AirPods Pro).

### `ProductDetailModel` (`GET api/v1/products/{id}/detail` → `ProductDetailResponse`)
`id, name, description, price (= salePrice), listPrice, discountPercent, videoURL (→ videoUrl), brand {id,name} (from brandId/brandName), category {id,name} (from categoryId/categoryName), configName, configs [ProductDetailConfig], stockQuantity (int?), averageRating (double?), totalReviews, warrantyMonths, attributes [{group,name,value}], variants [ProductDetailVariant], images [string]`.
- `ProductDetailConfig {productId, configName, price, selected}` = other configurations (e.g. storage) of the same `groupKey`, sorted by price; includes the current one (`selected=true`).
- `ProductDetailVariant {sku, color, price, listPrice, image, stockQuantity (int?)}` = one sellable SKU (colour) of this configuration.
- `stockQuantity` (product and SKU) is null when inventoryService is down (Feign fallback) → treat as unknown. `averageRating` is null when reviewService is down; `totalReviews` is then 0.
- `subCategoryIds`, `groupKey`, `status` and `additionalPrice` are not parsed (not used by the UI).

### `ProductCategory` (`product_catergory.dart` — file name misspelled)
`id, name, image, parentId?, parentName?`. Mock tree: `0 Electronics` → `1 Smartphones, 2 Watch, 3 Headphones` → level 2 (10–12, 20–21, 30–32). Helpers `electronicsRootCategories`, `subCategoriesOf(id)`.

### `FavoriteProduct` — `id, name, image, price` (5 mock products).

## Brand / Article
- `BrandModel` — `id, name, image` (hard cast). `mockBrands`: Apple, Samsung, Google.
- `ArticleModel` — `id, name, image, link, publishedAt, categoryId` (link opened in a WebView).

## Address (`address_model.dart`)
- `ProvinceModel` — `name, code, division_type, phone_code` (open-api.vn v2).
- `WardModel` — `name, code, division_type, province_code`.
- `AddressModel` — `id, name, phone, address, addressType ('home'|'office'), isDefault` (no fromJson; `mockAddresses` has 5 records).
- `UserAddressModel` (`model/address/user_address_model.dart`) — `AddressResponse`: `id, recipientName, phone, line1, ward, district, city, isDefault (defaultAddress), type (AddressType HOME|OFFICE|OTHER, unknown -> HOME)`; `toRequestJson()` sends the same fields plus `type`; `fullAddress` joins the non-empty parts.

## Cart / Orders
- `CartModel` — from `CartResponse`: `cartId, items[CartItemModel], totalItems, subtotal, voucherCode, voucherDiscount, total, locked`. `CartItemModel` — `itemId, productId, sku, name (productName), thumbnail, unitPrice, quantity, lineTotal, selected, availableQuantity (int?), inStock (bool?)`; `soldOut` = no price or `availableQuantity == 0` (unknown stock is not sold out), `exceedsStock`, `maxQuantity` (stepper cap). Amounts are `num` VND.
- `OrderSummary` (`model/order/order.dart`) — `GET orders` row: `id, status, total, paymentStatus, shippingStatus, createdAt, itemCount, firstItem {productId, sku, productName, thumbnail}`; `otherUnits` = `itemCount - 1` for "+n products"; `listFrom` accepts a list or a `{content}` page.
- `OrderDetail` — `OrderResponse`: items (`OrderItem` with `thumbnail`, `variantLabel`), amounts, `shippingAddressId, paymentMethod, status, paymentStatus, shippingStatus, timeline [OrderTimelineEvent], note, trackingCode, shippingProvider, createdAt, updatedAt`; `hasTracking`. Dates accept ISO strings or Jackson arrays (`parseBackendDate`).
- `OrderStatus` — backend values + `canCancel` (PENDING_PAYMENT, PAID) and `canConfirmReceived` (SHIPPING), same rules as the backend.
- Checkout: `CheckoutPreviewModel` (`items, subtotal, voucherDiscount, shippingFee (fixed mock), total, shippingAddress CheckoutPreviewAddress?`), `ShippingFeeEstimate` (`shippingFee, currency, estimatedDays, providerCode, baseFee, weightFee, locationFee`), `ShipmentTracking` (`orderId, trackingCode, provider, status, eta, events`).
- Errors: `ApiErrorBody` (`code, message, details List<Object?>, fieldErrors`), `StockShortage {sku, requested, available}` from 409 details, `AppException.messageKeyFor` maps codes/status to `error.*` keys.

## Reviews / Compare
- `ReviewModel` — `id, productId, userId, rating, authorName, title, content, images, helpfulCount, reportCount, status, verifiedPurchase (server-side), createdAt, updatedAt`; `displayName` = `authorName` or masked user id. `ReviewStats.from(list)` = total, average, histogram 1..5.
- `CompareProduct` — `id, name, brandName, categoryId, categoryName, price, listPrice, thumbnail, averageRating, attributes`; `hasDiscount`.

## Others
- `CardModel` — `id, name, number, expiryDate, cvv`; `lastFourDigits`. `mockCards` has 3 cards.
- `FaqModel` — `question, answer, type` (general/account/service/payment/order); `faqs` list has 12 entries.
- `Notification` — `id, title, message, type (NotificationType {order, promotion, billing, delivery}), notiTime, createdAt`. (Clashes with Flutter's `Notification` widget class — watch your imports.)
- `UserProfileModel` — `GET users/me`: `id, email, fullName, phone, avatarUrl, status` (the old mock `UserDetail` was removed).
- `TokenResponseDTO` — `value, expiredAt`.

## Models defined in UI files (not under `model/`)
- `ProductFilterType`, `PriceSortState`, `FilterSelection` — `screens/product/components/filter_list.dart`
- `FilterSheetApply`, `ProductFilterQueryKeys`, `_kAttributeSections` — `.../filter_pop_up.dart`
- `PriceRange`, `PriceRangeFilterHelper` — `.../price_filter_pop_up.dart`
- `ProductStorageOption`, `ProductColorOption` — `product_detail/components/product_variant_section.dart`
- `LocationPickStep` — `province_select_screen_controller.dart`
- `NotiSettingData` — `noti_setting_controller.dart`
