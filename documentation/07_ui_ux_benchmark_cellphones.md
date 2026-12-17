# 07 — UI/UX benchmark: CellphoneS (mobile web) vs micro-eco-ui

Benchmark date: 2026-12-16. Source: https://cellphones.com.vn opened at a mobile viewport (412×915).
Screenshots: `docs_assets/` (copied from the research session).

Scope reviewed on CellphoneS: Home, category page (`/mobile.html`), brand page (`/mobile/apple.html`), product detail page (`/iphone-17-pro.html`).

---

## 1. How CellphoneS organizes the mobile UI

### 1.1 Global shell
| Element | Behaviour |
|---|---|
| Promo strip | Thin black bar on top ("Xả kho giảm đến 90%") + auto-scrolling USP ticker (genuine product, VAT invoice, fast delivery, trade-in). |
| Sticky header (red) | Logo · **search bar always visible** · "Xem giá tại <province>" (price/stock by location) · cart icon with badge. Stays pinned while scrolling. |
| Bottom navigation | 5 tabs: **Trang chủ · Danh mục · Cửa hàng · Thông báo · Tài khoản**. Cart is NOT a tab — it lives in the header. Notifications ARE a tab. |
| Floating helpers | AI shopping assistant bubble (bottom-right), dismissible mascot promo (left), "Lên đầu" (back to top) button on long pages. |
| Cookie consent | Bottom sheet on first visit. |

### 1.2 Home
1. Hero banner carousel with dot indicator (campaign banners per brand/product).
2. **Quick-action icon row**: Deal sốc · Định giá máy · Ưu đãi giáo dục · Thu cũ đổi mới · B2B.
3. Full-width campaign banner (12.12 sale).
4. **Category icon grid** (2 rows, horizontally paged): Điện thoại, Tablet, Laptop, Gia dụng, Âm thanh, Đồng hồ, Camera, PC/Màn hình, Tivi…
5. **Tabbed product rails**: "Deal sốc mỗi ngày / Sản phẩm hot trend / Hàng mới về", each with sub-category chips (Tất cả, Củ cáp, Chuột bàn phím, Sạc dự phòng…).
6. One horizontal product rail **per category** (Điện thoại, Máy tính bảng, Laptop, Âm thanh, Đồng hồ, Tivi, Gia dụng, Hàng cũ…), each with a "Xem tất cả" link.

### 1.3 Category page (Điện thoại) and brand page (Apple)
Same template for both, only the "level" changes:
1. **Breadcrumb** (Trang chủ / Điện thoại / Apple).
2. Banner carousel specific to the category/brand.
3. Row of **brand logo tiles** + "Xem tất cả" (category) — or **series chips** (iPhone 18 Series, iPhone 17 Series…) on the brand page.
4. **"Chọn theo nhu cầu" / "Chọn theo dòng"** — large image cards (Chơi game, Pin trâu, 5G, Chụp ảnh đẹp… / Pro Max, Pro, Tiêu chuẩn, E series).
5. **"Chọn theo tiêu chí"** — horizontally scrollable criteria chips (Sẵn hàng, Xem theo giá, Hàng mới về…).
6. **Sticky sort/filter bar**: Phổ biến · Khuyến mãi HOT · Giá ⇅ · Bộ lọc — sticks below the header when the list scrolls.
7. 2-column product grid, then long SEO/editorial content ("Giá iPhone bao nhiêu…", buying guide, FAQ).

### 1.4 Product card (≈183×405 px on mobile)
Top to bottom:
- Badges on the image: **"Giảm 9%"** (red, top-left) and **"Trả góp 0%"** (blue outline, top-right).
- Product image (fixed square area).
- Name (2 lines max).
- **Sale price (red, bold) + original price struck through.**
- **Key spec chips**: `6.3 inches` `256 GB`.
- Member price line: "Smember giảm đến 320.000đ".
- Promo text box (1–2 lines, truncated).
- Footer row: **delivery time "2 Giờ"**, **rating ★5**, favourite heart.
- "So sánh" (compare) checkbox.

### 1.5 Product detail page
1. Breadcrumb (horizontally scrollable).
2. Media gallery: video first (YouTube), then images; separate "Video" / "Tính năng nổi bật" tabs.
3. Name + **rating with count ("5 (38 đánh giá)")** + quick tabs: **Mô tả · Thông số · So sánh · Bảo hành · Yêu thích** (jump to sections).
4. **Storage options as tiles** (256GB / 512GB / 1TB) — each is a separate product URL.
5. **Colour options as tiles with thumbnail + price per colour**; selected tile has red border + check mark; out-of-stock shows "Giá liên hệ".
6. "Khuyến mãi đi kèm" box (numbered promotions with "Xem chi tiết").
7. Trade-in block ("Lên đời chỉ từ …", "Trợ giá đến …") + "Định giá máy chuyên sâu".
8. **Sticky bottom purchase bar**: price (strike + sale) · call icon · **"Trả góp 0% – 3.199.000đ/tháng"** · **"Mua ngay"** (primary red) · add-to-cart icon.
9. Spec table, highlights article, comparison links, warranty policy, long FAQ.

---

## 2. Comparison with micro-eco-ui (current code)

| Area | CellphoneS | micro-eco-ui today | Gap |
|---|---|---|---|
| Header search | Search bar always visible in sticky header on every page | Search is a separate tab (`SearchScreen`); Home has `GlobalSearchBar` only on some screens | Medium |
| Bottom nav | Home · Danh mục · Cửa hàng · Thông báo · Tài khoản (cart in header with badge) | Home · Search · Favorite · Cart · Account (`TabScreen`) | Low — ours is a valid pattern; add cart badge |
| Location-based price | "Xem giá tại <tỉnh>" in header | Not present (province picker exists only in address book) | Low (business-dependent) |
| Home layout | Hero carousel → quick actions → category icon grid → tabbed rails → per-category rails | Category chips ("All" + roots) → single product grid (**mock data**, `ProductService.getProducts`) | **High** |
| Category → brand entry | Brand logo tiles + "Xem tất cả" on the category page | Brands only reachable from `SearchScreen` (root category list + brand grid); `BrandInCategoryList` pills on product list | Medium |
| "Shop by need" | Image cards (gaming, battery, 5G, camera) | Same idea exists as filter option `usageNeeds` inside `FilterPopUp`, hidden behind the sheet | Medium — surface it as cards/chips |
| Criteria chips | Horizontal chips (in stock, by price, new) | `CriteriaList` exists | ✅ Similar |
| Sort/filter bar | **Sticky** under header while scrolling | `FilterList` scrolls away with content | **High** (cheap fix) |
| Breadcrumb | On every listing/PDP | None | Low on mobile app (back button covers it) — optional |
| Product card badges | % discount + "Trả góp 0%" badges | "Tax label" badge + favourite button | Medium |
| Card key specs | Spec chips (screen size, storage) | None | **High** — strongest scan aid for phones |
| Card trust signals | Rating ★, delivery "2 Giờ", member price, compare | Student-discount box only (hard-coded 3%); no rating/delivery shown although `ProductModel` has `rating`, `reviewsCount` | **High** |
| Card layout robustness | Fixed image area, text truncated | Was overflowing (fixed today with `Expanded`) | ✅ Fixed |
| PDP variant UX | Storage tiles + colour tiles **with price & thumbnail**, selected state with check mark | `ProductVariantSection` has storage + colour; colour price derived from `variant.value` | Low — align visuals (price under colour, check mark) |
| PDP section tabs | Mô tả · Thông số · So sánh · Bảo hành jump tabs | Long single scroll (header, variants, tech table, rating) | Medium |
| PDP sticky buy bar | Price + installment + **Mua ngay** + add-to-cart, always visible | Bottom outline/filled/icon buttons, **not wired to cart** | **High** |
| Promotions on PDP | Numbered promo box | None | Medium (needs backend data) |
| Rating summary | Stars + count near title | `ProductRatingSection` lower on page, **static data** | Medium |
| Back-to-top | Floating "Lên đầu" on long lists/PDP | None | Low (cheap) |
| Empty/loading states | Skeletons on rails | `Skeletonizer` used | ✅ Similar |
| Long editorial/SEO content | Huge (web SEO driven) | Articles (`ArticleList` → WebView) + `FaqSection` | ✅ Good enough for an app; keep collapsed |

---

## 3. Recommended improvements (prioritised)

### P1 — high impact, low/medium effort — **DONE** (items 1–4 implemented; item 9 cart badge also done)
> Status: (1) pinned `FilterList` via `CustomScrollView`; (2) product card has `-X%` badge, rating row and data-driven `promoText` box (key-spec chips still need backend data); (3) sticky purchase bar wired to `CartScreenController.addToCart`; (4) Home = banner → category chips → per-category rails from `searchProduct`.
1. **Sticky sort/filter bar on ProductList** — wrap `FilterList` in a `SliverPersistentHeader(pinned: true)` (convert `ProductListPage` body to `CustomScrollView`). Users can re-sort/filter without scrolling back up.
2. **Richer product card** (`lib/components/product/product_item.dart`):
   - discount badge `-X%` computed from `price`/`discountPrice` (replace/next to tax label);
   - 1 line of key spec chips (needs backend to expose e.g. `highlightSpecs: ["6.3 inches","256 GB"]` in search results, or reuse 2 attributes);
   - footer row: `★ rating (reviewsCount)` from `ProductModel` (fields already exist);
   - keep the promo box but make it data-driven instead of the hard-coded 3% student discount.
3. **Sticky purchase bar on ProductDetail** — `bottomNavigationBar` with price (sale + strike), `Thêm vào giỏ` (icon) and `Mua ngay` (primary), wired to `CartScreenController` (currently buttons do nothing).
4. **Home uses real data** — replace `ProductService.getProducts` mock with `searchProduct(categoryId: …)` and restructure Home as: hero banner carousel → category icon grid (root categories, already from API) → one horizontal rail per root category with "Xem tất cả" → `AppRoutes.productList`.

### P2 — medium impact
5. [DONE] **Brand entry on category level** — show `BrandInCategoryList` as logo tiles + "Xem tất cả" at the top of ProductList when only `categoryId` is set (already loaded via `getBrandsByCategory`).
6. [DONE] **"Chọn theo nhu cầu" cards** — surface the `usageNeeds` options (`Chơi game`, `Pin trâu`, `Chụp ảnh đẹp`…) as tappable image cards that call `applyFilterSheet` with `{usageNeeds: [x]}`. No backend change needed.
7. [DONE] **PDP jump tabs** (Mô tả / Thông số / Đánh giá) using `Scrollable.ensureVisible` on section keys; move rating summary (stars + count) right under the product name.
8. [DONE] **Colour tiles show price + selected check mark** in `ProductVariantSection` to match the familiar pattern.
9. [DONE] **Cart badge** on the Cart tab icon (count from `CartScreenController.itemCount`).

### P3 — nice to have
10. [DONE] Floating **back-to-top** button on ProductList/PDP after scrolling > 1.5 screens.
11. **Compare** checkbox on cards + compare tray (needs a compare screen — larger feature).
12. Search bar in the Home app bar that routes to the Search tab (keeps the current tab structure but gives the CellphoneS "search first" feel).
13. Promotions box on PDP and installment price ("Trả góp 0% – x đ/tháng") once backend supplies promo/installment data.

### Design round (interface review, tokens, copy, polish) - **DONE**

- Semantic colour tokens, type scale, `AppRadii`/`AppShadows`/`AppMotion`, AA contrast, text scale clamp 1.0-1.3, 48px touch targets and tooltips on touched screens, copy moved to translation keys. See `08_interface_review.md` and `02_architecture.md` (Design tokens).

### Things we already do well (keep)
- Criteria chips, filter bottom sheet with attribute groups, price range slider (`PriceFilterPopUp`) — on par with CellphoneS.
- Skeleton loading everywhere.
- Storage variants as separate products (`products/storage-variants`) — same model as CellphoneS (each storage = own URL/id).
- Articles + FAQ on product list.

---

## 4. Screenshots
| Screen | File |
|---|---|
| Home (top) | `docs_assets/cps_mobile_home_1.png` |
| Category page | `docs_assets/cps_mobile_category_1.png` |
| Brand page | `docs_assets/cps_mobile_brand.png` |
| PDP — variants, promotions, sticky buy bar | `docs_assets/cps_mobile_pdp_2.png` |
