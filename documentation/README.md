# micro-eco-ui — Knowledge Base

KB for anyone (human or agent) who needs to change the `micro-eco-ui` code (Flutter, package `ecommerce_app`).
Read in order when onboarding; jump straight to the relevant file for quick lookups.

| File | Answers |
|---|---|
| [01_overview_tech_stack.md](01_overview_tech_stack.md) | What the app does, which libraries it uses, how to run it |
| [02_architecture.md](02_architecture.md) | Bootstrap, DI (GetX bindings), routing, per-tab nested navigators, BaseScreen |
| [03_networking_api.md](03_networking_api.md) | DioService, base URLs, token/interceptor, endpoint list + params, which services are real vs mock |
| [04_features_screens.md](04_features_screens.md) | Each screen: route, controller, state, APIs called, behavior |
| [05_data_models.md](05_data_models.md) | Models + JSON keys returned by the backend |
| [06_conventions_known_issues.md](06_conventions_known_issues.md) | How to add screens/APIs, conventions, known bugs / tech debt |
| [07_ui_ux_benchmark_cellphones.md](07_ui_ux_benchmark_cellphones.md) | UI/UX benchmark vs CellphoneS mobile web + prioritised improvements |

Overall directory structure: [`../PROJECT_STRUCTURE.md`](../PROJECT_STRUCTURE.md).

**Quick lookup: "which file does what"**
- Add/change a route → `lib/constants/app_routes.dart` + `lib/common/routes/app_pages.dart`
- Add an endpoint → `lib/constants/api_path.dart` + `lib/data/service/<domain>_service.dart`
- Change the product service base URL → `.env` (`PRODUCT_SERVICE_BASE_URL`) **and** uncomment `dotenv.load` in `main.dart`
- UI text → `assets/translations/en.json` (keys like `signIn.loading`, used via `tr('...')`)
- Colors/theme → `lib/constants/app_color.dart`, `app_theme.dart`, `common/theme/theme_service.dart`

_Code snapshot taken: 2026-12-15. If the code has changed, verify against the source before trusting this KB._
