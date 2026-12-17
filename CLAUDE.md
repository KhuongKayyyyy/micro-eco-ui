# micro-eco-ui - Agent instructions

Flutter e-commerce app (package `ecommerce_app`), GetX (state, routing, DI) + Dio + easy_localization.
Backend: `../micro-eco-be` (11 Spring Boot services behind an api-gateway on port 8000). App starts in `vi`.

## Mandatory workflow (every task)
1. **Read the plan first.** Open `documentation/README.md`, then the plan of the current work
   (now: `documentation/09_plan_backend_integration.md`, including its "Decisions" section). Do only the phase/scope you were asked for.
2. **Trace before editing.** Read the screens, controllers, services, models and routes your change touches
   (see `PROJECT_STRUCTURE.md`, `documentation/02_architecture.md`, `03_networking_api.md`, `04_features_screens.md`, `05_data_models.md`).
3. **Check the backend contract in code.** Start at `../micro-eco-be/docs/ai-context/START-HERE.md`
   (`02-endpoints.md` = path + Controller:line, `03-data-model.md`, `04-flows-and-integration.md`), then open the
   controller/DTO (`<service>/.../controller`, `service/*Service.java` inner classes or `dto/`). Never guess a path or field name.
4. **Then edit** - minimal, consistent with existing code style.
5. **Report back:** files changed/added, new translation keys, anything unresolved, any backend mismatch found.

## Agent scope
- Coding agents (Copilot, Claude Code, Gemini...) **only read and edit code/docs**.
- Do **not** run builds, tests, `flutter`/`dart` commands, git, adb, scripts or other shell commands - the user runs them
  separately (through the Edit Shell Agent). **Never commit or push.**

## Rules
- **No Vietnamese in Dart source** (comments, identifiers, log/exception messages). Dart files are ASCII-only.
  Exceptions: backend filter values in `filter_pop_up.dart` that must match Mongo data; Vietnamese test strings use `\u` escapes.
- **Every user-visible string goes through `tr()`**; add each key to BOTH `assets/translations/en.json` and `vi.json`
  (key parity required; `vi.json` is real Vietnamese, UTF-8).
- **Design tokens only:** colors `context.appColors` (`app_semantic_colors.dart`), text `context.appText` (`app_typography.dart`),
  radii/shadows/motion `app_design_tokens.dart` (`AppMotion`, reduced-motion aware). No hard-coded hex / font sizes.
- Prices: VND via `formatPrice` (`lib/common/utils/price_format.dart`).
- Accessibility: tap targets >= 48dp, tooltips/semantics on icon buttons; text scale is clamped to 1.3.
- **No new packages**; do not change pubspec dependencies, platform folders (android/ios/linux/macos/windows/web) or `.env`
  unless the task explicitly says so. Never commit `pubspec.lock` or generated plugin files.
- Networking: all backend calls go through the gateway (`AppEnv.apiBaseUrl`, paths in `lib/constants/api_path.dart`).
  Successful responses are raw DTOs; errors use the shared `ApiResponse`/`ApiError` envelope. Writes that need it send `Idempotency-Key`.
- Mock data only behind `kUseMockData`; never silently fall back to mocks on API errors - show an error state with Retry.
- Documentation (`documentation/*.md`, this file) is written in English. Update the matching doc when behavior changes.

## Project map (short)
- `lib/screens/<feature>/<name>_screen.dart` + `<name>_screen_controller.dart` (GetxController, `.obs` state).
- `lib/data/service/*` (API services), `lib/data/dio/*` (DioService, interceptor, errors), `lib/models/*`, `lib/components/*` (shared widgets).
- Main tabs: Home, Search, Favorite, Cart, Account (`lib/screens/tab/`), nested navigators per tab.
