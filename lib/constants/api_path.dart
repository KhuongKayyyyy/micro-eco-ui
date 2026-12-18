class ApiPath {
  // ---------------------------------------------------------------------
  // All backend paths are relative to AppEnv.apiBaseUrl (API gateway).
  // Paths have no leading slash. `{name}` placeholders are replaced with
  // [fill].
  // ---------------------------------------------------------------------

  /// Replaces `{name}` placeholders in [template] with URL-encoded values.
  static String fill(String template, Map<String, String> values) {
    var result = template;
    values.forEach((key, value) {
      result = result.replaceAll('{$key}', Uri.encodeComponent(value));
    });
    return result;
  }

  // address (provinces.open-api.vn, not part of the gateway)
  static const String getAllProvinces = '/p';

  /// Use with `?depth=2` to load nested [wards] for that province.
  static String provinceByCode(int code) => '/p/$code';

  // catalog: products
  static const String products = 'api/v1/products';
  static const String productSearch = 'api/v1/products/search';
  static const String productSuggest = 'api/v1/products/suggest';
  static const String productCompare = 'api/v1/products/compare';
  static const String productById = 'api/v1/products/{id}';
  static const String productDetailById = 'api/v1/products/{id}/detail';
  static const String productConfigs = 'api/v1/products/{id}/configs';

  /// Highest available price for the given filters.
  /// Optional query params: `categoryId`, `brandId`
  static const String productHighestPrice = 'api/v1/products/highest-price';

  // search (searchService). Its index (`search_documents`) is filled by
  // productService on create/update/delete and by its full reindex; it can
  // still be empty on a fresh database. See SearchService.
  /// Query: keyword, brandId, categoryId, minPrice, maxPrice, sortBy
  /// (price | name, default updatedAt), sortDirection, page, size.
  static const String searchProducts = 'api/v1/search/products';

  /// Query: keyword. Returns `{suggestions: [String]}`.
  static const String searchSuggest = 'api/v1/search/suggest';

  /// Returns `{items: [{keyword, hits}]}` (top 10).
  static const String searchTrendingKeywords = 'api/v1/search/trending-keywords';
  static const String searchFilterMetadata = 'api/v1/search/filter-metadata';

  // catalog: brands
  static const String brands = 'brand';
  static const String brandById = 'brand/{id}';
  static const String brandByCategory = 'brand/by-category/{categoryId}';

  // catalog: categories
  static const String productCategories = 'product-categories';
  static const String productCategoryById = 'product-categories/{id}';
  static const String rootProductCategories = 'product-categories/rootCategory';
  static const String productCategoriesByParent =
      'product-categories/byParent/{parentId}';

  // catalog: articles
  static const String articleByCategory = 'articles/by-category/{categoryId}';

  // auth
  static const String authRegister = 'api/v1/auth/register';
  static const String authLogin = 'api/v1/auth/login';
  static const String authRefreshToken = 'api/v1/auth/refresh-token';
  static const String authGuestToken = 'api/v1/auth/guest-token';
  static const String authLogout = 'api/v1/auth/logout';
  static const String authForgotPassword = 'api/v1/auth/forgot-password';
  static const String authVerifyOtp = 'api/v1/auth/verify-otp';
  static const String authResetPassword = 'api/v1/auth/reset-password';

  // user
  static const String userMe = 'api/v1/users/me';
  static const String userMeAvatar = 'api/v1/users/me/avatar';
  static const String userMePassword = 'api/v1/users/me/password';
  static const String userMeAddresses = 'api/v1/users/me/addresses';
  static const String userMeAddressById =
      'api/v1/users/me/addresses/{addressId}';

  // cart
  static const String cart = 'api/v1/cart';
  static const String cartItems = 'api/v1/cart/items';
  static const String cartItemById = 'api/v1/cart/items/{itemId}';
  static const String cartApplyVoucher = 'api/v1/cart/apply-voucher';
  static const String cartVoucher = 'api/v1/cart/voucher';
  static const String cartSelectShippingAddress =
      'api/v1/cart/select-shipping-address';
  static const String cartPreviewCheckout = 'api/v1/cart/preview-checkout';

  /// USER token only. Body `{guestId}` (`GUEST_<uuid>`); merges the guest
  /// cart by SKU and deletes it. Idempotent.
  static const String cartMergeFromGuest = 'api/v1/cart/merge-from-guest';

  // orders
  static const String orderCheckout = 'api/v1/orders/checkout';

  /// Plain list by default; `?paged=true&page=&size=` returns a page object.
  static const String orders = 'api/v1/orders';
  static const String orderById = 'api/v1/orders/{orderId}';
  static const String orderCancel = 'api/v1/orders/{orderId}/cancel';
  static const String orderConfirmReceived =
      'api/v1/orders/{orderId}/confirm-received';
  static const String orderTimeline = 'api/v1/orders/{orderId}/timeline';

  // shipping
  static const String shippingFeeEstimate = 'api/v1/shipping/fee-estimate';
  static const String shippingProviders = 'api/v1/shipping/providers';
  static const String shippingTracking =
      'api/v1/shipping/tracking/{trackingCode}';

  // payments
  static const String paymentIntents = 'api/v1/payments/intents';
  static const String paymentIntentConfirm =
      'api/v1/payments/intents/{id}/confirm';
  static const String paymentById = 'api/v1/payments/{paymentId}';

  // reviews
  static const String productReviews = 'api/v1/products/{productId}/reviews';
  static const String reviews = 'api/v1/reviews';
  static const String reviewById = 'api/v1/reviews/{reviewId}';
  static const String reviewVoteHelpful =
      'api/v1/reviews/{reviewId}/vote-helpful';
  static const String reviewReport = 'api/v1/reviews/{reviewId}/report';
}
