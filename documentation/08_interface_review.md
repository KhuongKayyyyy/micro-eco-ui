# 08 — Interface review (f51683f + 4d010b2)

Method: `interface-review` skill (web skill, principles translated to Flutter). Line numbers refer to head `4d010b2`
unless marked *(fixed)*.

## Scope

| Field | Value |
|---|---|
| Target | `f51683f^..4d010b2` (P1 round + P2 round); no uncommitted UI changes |
| Files in scope | 30 changed files under `lib/`, `assets/translations/`, `test/` |
| Excluded | `pubspec.lock`, generated plugin files |
| Surfaces expanded | Home, ProductList, ProductDetail, Cart tab, Search tab (shares `ProductItem`), filter bottom sheet |

## Coverage

| Domain | Evidence | Result |
|---|---|---|
| Accessibility | tap targets, tooltips, semantics, text scale, reduced motion | 6 findings |
| Layout | product card, rails, grids at large text | 2 findings |
| Writing | hard-coded strings, error copy | 3 findings |
| Typography | literal font sizes | 1 finding |
| Color | contrast of price / badge / muted text | 4 findings |
| UI | radii, shadows, icon sizes | 2 findings |
| Motion | durations, reduced motion | 3 findings |

## Findings (ranked)

| # | Severity | Domain | Status | Location | Issue | Resolution |
|---|---|---|---|---|---|---|
| 1 | HIGH | Accessibility | Pre-existing | `main.dart:136` | `TextScaler.linear(1.0)` blocks user text scaling | Fixed in task D (clamp 1.0–1.3) |
| 2 | HIGH | Color | Introduced | `product_item.dart:185,205` | Price red `#E53935` on white is 4.23:1 (needs 4.5:1 at 13 px bold) | Fixed in task B (`price` token `#C62828`) |
| 3 | HIGH | Color | Introduced | `product_item.dart:115-127` | White `-X%` text on `#E53935` is 4.23:1 at 10 px; tax badge `#3A6FD7` on `#EAF1FF` is 4.18:1 | Fixed in task B (`badgeDiscount`, `infoFg` tokens) |
| 4 | HIGH | Color | Introduced | `product_item.dart:176,193`, `product_detail_screen.dart:167` | Struck price / out-of-stock use `gray400` `#9FA8B6` = 2.4:1 on white | Fixed in task B (`textMuted` darkened to AA) |
| 5 | HIGH | Writing | Introduced (L10n rule) | `product_item.dart:182,190,202`, `product_detail_screen.dart:203` | Vietnamese `đ` literal in Dart source; two different thousand separators (`,` card vs `.` detail) | **Fixed now**: shared `lib/common/utils/price_format.dart` (`formatPrice`, `\u0111` escape, `.` separator) |
| 6 | MEDIUM | Accessibility | Introduced | `home_screen.dart:176-188` | "View all" tap area ≈ 26 px high | **Fixed now**: min height 48 |
| 7 | MEDIUM | Accessibility | Introduced | `product_item.dart:148` | Favorite `IconButton` is 36x36 with no tooltip | Fixed in task D |
| 8 | MEDIUM | Accessibility | Introduced | `tab_screen.dart:50-62` | Cart badge count not exposed to screen readers; cart tab has no semantics label | Fixed in task D |
| 9 | MEDIUM | Accessibility | Introduced | `product_detail_screen.dart:221,265,305`, `usage_need_list.dart:43` | Custom `InkWell` buttons: `_SectionTabs`, buy-now have no `Semantics(button)`; usage cards lack a label | Fixed in task D |
| 10 | MEDIUM | Writing | Introduced | `home_screen.dart:171` | Placeholder `'Loading category'` hard-coded English | Fixed in task C (translation key) |
| 11 | MEDIUM | Writing | Pre-existing | `product_detail_screen.dart:41`, `product_detail_screen_controller.dart:73,115` | Hard-coded Vietnamese error strings in Dart; errors do not say what to do next | Fixed in task C |
| 12 | MEDIUM | Writing | Pre-existing | `product_list_page.dart:30,159` | Hard-coded `'Product list'`, `'No products'` | Fixed in task C |
| 13 | MEDIUM | Motion | Introduced | `tab_screen.dart:79-145` | `AnimatedScale` (180 ms) ignores reduced motion; cart badge appears/changes without feedback | Fixed in task D |
| 14 | MEDIUM | Motion | Introduced | `back_to_top_scope.dart:62,82` | Raw durations (350/200 ms), not tokens | Fixed in task D |
| 15 | MEDIUM | Layout | Introduced | `home_screen.dart:21-22` | Fixed rail height 310 px; will overflow at large text scale | Fixed in task D (scale-aware rail height) |
| 16 | LOW | Typography | Introduced | all touched widgets | Literal `fontSize:` values (10–18) instead of a type scale; sizes 10/11 px are very small | Fixed in task B (TextTheme scale, min 11) |
| 17 | LOW | UI | Introduced | `product_item.dart`, `product_detail_screen.dart` | Ad-hoc radii (8/10/12/14/16) and two shadow recipes | Fixed in task D (`AppRadii`, `AppShadows`) |
| 18 | LOW | UI | Introduced | `product_item.dart:214` | Star `#FFB400` on `gray100` is 1.66:1 (graphic needs 3:1) — acceptable only because the number is shown next to it | Listed, token `warning` used; not changed |
| 19 | LOW | Motion | Introduced | `product_detail_screen_controller.dart:40` | Scroll-to-section 300 ms literal | Fixed in task D (token) |
| 20 | LOW | Comments | Pre-existing | `product_list_page_controller.dart:110,113,266` | Vietnamese comments | **Fixed now** (English) |

Removed-signal check (`-` side of the diff): the 9 deleted files under `screens/product/components/` were exact
duplicates of the kept copies; the old hard-coded 3% student promo was replaced by data-driven `promoText`; the removed
non-functional bottom buttons were replaced by the purchase bar. No accessibility attribute was removed without a
replacement.

## Pre-existing (not this change's responsibility)

| Severity | Domain | Location | Issue |
|---|---|---|---|
| MEDIUM | Color | `app_color.dart:26` | `gray500` `#A5AFB9` is lighter than `gray400`; scale is not monotonic (2.2:1 on white) |
| MEDIUM | Color | `app_color.dart:17,18` | `statusWarn` (2.5:1) and `statusSuccess` (2.6:1) fail as text colours (fixed: text now uses semantic tokens) |
| LOW | Layout | `search_screen.dart:108,157` | Search tab still uses inline hex colours |

## Fixed in this review step

- `lib/common/utils/price_format.dart` (new), used by `product_item.dart` and `product_detail_screen.dart`.
- `home_screen.dart`: 48 px "View all" target.
- `product_list_page_controller.dart`: Vietnamese comments translated.

## Verification

- `dart analyze lib`: see final report. Rendered verification: **Not verified** (no `flutter run` allowed).

## Resolution status (design round B-D)

- Contrast failures (price red, muted grays, tax badge, white on red): fixed with semantic tokens (`AppSemanticColors`); all text pairs are >= 4.5:1 (see 02_architecture.md "Design tokens").
- Hard-coded literals in touched widgets replaced by tokens, the type scale (`context.appText`), `AppRadii`, `AppShadows` and `AppMotion`.
- Text scaler clamped to 1.0-1.3; Home rails and the ProductList grid grow with the text scale.
- Hard-coded copy moved to translation keys (filter sheet, FAQ, article list, product detail errors, empty states).
- Icon-only buttons in the touched screens have tooltips; favourite and "View all" have 48px targets.
- Resolved (follow-up round): cart quantity stepper and cost expander are `IconButton` controls (48dp, tooltips, live-region semantics, animated change, decrease disabled at 1); filter/usage-need option labels translated via `filterOptionLabel` (backend values unchanged); FAQ and customer-service dead taps wired or removed; status colours used as text now use `dangerText`/`successText`/`warningText`/`info` (measured >= 4.5:1 light and dark, including 12% tints); filter sheets use `AppMotion` enter/exit durations; colour/storage tiles animate border and check badge; header image cross-fades (all respect reduced motion).
- Still open: dark theme and rendered output not visually verified; cart prices still use mock `\$` formatting.

## Verdict

`Block` applied to the original commits; after B-D the HIGH findings are closed. Remaining items are listed above.
