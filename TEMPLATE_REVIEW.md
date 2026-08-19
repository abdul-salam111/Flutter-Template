# Flutter Template — Senior Review & Improvement Plan

**Reviewer stance:** honest, deep pass over every layer of `lib/`, the `bricks/` code generators, and project config. Goal: turn this into a template we can confidently clone for every new client project.

**Bottom line up front:** the architectural skeleton (Clean Architecture + Provider + GetIt + Either-based error handling) is genuinely solid and worth keeping. But the template is not yet "boring and reliable" enough to hand to a junior on day one — it has a compile-breaking bug, a broken default test, leftover business data from a previous client project, a non-functional dark-mode toggle, an unwired splash screen, and a code-generation system (the "bricks") that is fragile, out of sync with the hand-written code, and in one case ships **older** package versions than the template itself uses. None of this is unfixable; most of it is a few focused days of work. Below is everything, ranked so we can triage.

---

## 0. How to read this

- 🔴 **Blocker** — breaks builds/tests or ships real security/data risk. Fix before this is used again.
- 🟠 **High** — will bite every project cloned from this template (bugs, inconsistency, missing infra).
- 🟡 **Medium** — quality/scalability debt. Fine short-term, expensive if we grow features first and fix later.
- 🟢 **Low / polish** — nice-to-have, sequencing, naming.

Each item has: what I found → why it matters → what to do.

---

## 1. 🔴 Blockers

### 1.1 Duplicate extension members — ambiguous, won't compile once used ✅ FIXED
`String` has **two** extensions declaring the same getters, both funneled into the global barrel `app_exports.dart`:

| Member | Declared in | Declared again in |
|---|---|---|
| `isValidPassword` | `core/utils/extensions.dart:65` | `core/utils/validators.dart:41` |
| `isNumeric` | `core/utils/extensions.dart:68` | `core/utils/validators.dart:100` |
| `isPalindrome` | `core/utils/extensions.dart:106` | `core/utils/validators.dart:258` |
| `toDoubleOrNull` / `toIntOrNull` | `core/utils/extensions.dart:80,83` | `core/utils/currency_utils.dart:114,117` |

Because every file imports `app_exports.dart`, and both extensions apply to `String` with no subtype relationship between them, Dart cannot pick a "most specific" one — any code that calls `"x".isNumeric` or `"x".isValidPassword` today is an **ambiguous extension member** compile error. The only reason `flutter analyze`/`flutter run` currently "works" is that nothing in `lib/` happens to call these particular getters yet. The moment a page uses `Validator.validatePassword` behind the scenes it's fine (that's a static method, not the getter), but the first person who writes `email.isNumeric` in a new feature hits a wall and has no idea why.

**Fix:** `extensions.dart` should own generic string helpers (capitalize, truncate, etc.) and **not** re-implement validation logic. Delete the validation-flavored getters from `extensions.dart` entirely and make `validators.dart`'s `StringValidationExtensions` the single source of truth. Same for the numeric parsing helpers — keep them in one place (`type_conversion.dart` or `currency_utils.dart`, not both).

**Resolution:** removed `isValidPassword`, `isNumeric`, `isPalindrome`, `toDoubleOrNull`, and `toIntOrNull` from `extensions.dart`'s `StringExtensions` — confirmed via grep that nothing in `lib/` referenced those particular copies, so `validators.dart` (validation) and `currency_utils.dart` (numeric parsing) are now the sole owners. Also dropped `isValidUrl` from `extensions.dart` (unused, duplicate intent of `validators.dart`'s `isValidURL` with a weaker regex — not a compile-ambiguity since the name differs, but it violated the same "extensions.dart shouldn't own validation" principle, so cleaned it up while in there). Added a header comment on `StringExtensions` warning future contributors not to reintroduce this. `extensions.dart` now only has `isNullOrEmpty`, `capitalize`, `truncate`, `removeWhitespace`, `reverse`, and `toText`.

### 1.2 The only test in the repo does not test this app, and fails ✅ FIXED
`test/widget_test.dart` is the untouched `flutter create` counter-app smoke test — it pumps `MyApp`, taps a `+` icon, and expects a counter to go from `0` to `1`. This app has no counter. `MyApp` renders `SigninPage` via `MaterialApp.router`. Running `flutter test` today either fails outright or (best case) is testing nothing meaningful.

**Fix:** either delete the file or replace it with one real smoke test (e.g. "app boots and shows the sign-in form"). Shipping a red test suite in a template teaches every team that starts from it that tests don't matter here.

**Resolution:** replaced `test/widget_test.dart` with a real smoke test that resets and re-populates GetIt (`sl.reset()` + `setupLocator()`) in `setUp`, pumps the real `MyApp` through its actual `MaterialApp.router` + DI wiring, and asserts it lands on `SigninPage` with a visible "Sign In" button and two `CustomTextFormField`s. Verified green: `flutter test` → `1 passed`. This also incidentally proves the app's DI graph, routing, and sign-in screen build without crashing — a more useful baseline than the old counter test ever was.

### 1.3 Production API base URL from a real, unrelated client baked into the template ✅ FIXED
`core/constants/api_endpoints.dart`:
```dart
static const baseUrl = "https://api.bigstaruae.com/v1/";
```
This is a live-looking production domain from a previous/other client project, hardcoded into what's supposed to be a generic starting point. Every new project cloned from this template silently points at somebody else's API until someone remembers to change it — and if they forget, requests just fail confusingly (or worse, don't fail and hit a real server).

**Fix:** ship an obviously fake placeholder (`https://api.example.com/v1/`) and, more importantly, move base URL to environment/flavor config (see §3.1) instead of a hardcoded constant at all.

**Resolution:** `baseUrl` now points at `https://api.example.com/v1/` with a doc comment pointing at §2.4 (env/flavor config) as the real fix. Also cleaned up the two endpoint paths while in the file: `loginByUid`/`signupUser` both pointed at the same `user/signinUid` path (a copy-paste bug — signup silently hit the login endpoint), and `signinUid` was itself leftover naming from the same previous client. Both now point at generic, distinct paths (`auth/login`, `auth/signup`). Environment/flavor config (§2.4) is still open — this only removes the leaked real domain and the copy-paste bug, it doesn't add dev/staging/prod switching.

### 1.4 Leftover client-specific data in "generic" storage keys ✅ FIXED
`core/local_storage/storage.dart`:
```dart
static const String selectedSector = 'selected_sector';
static const String selectedTown = 'selected_town';
static const String salesmanInfo = 'salesmanInfo';
```
These are domain concepts from a sales/distribution app (sectors, towns, salesmen) — not generic template concerns. Same category of issue as §1.3: the template isn't actually generic yet, it's a specific project with the business logic stripped out but its fingerprints left behind. This also erodes trust — a new hire cloning this will wonder what a "salesman" has to do with their food-delivery app.

**Fix:** strip to genuinely generic keys (`token`, `userId`, `userDetails`, `loggedIn`) and document how to add project-specific keys.

**Resolution:** removed `selectedSector`, `selectedTown`, `salesmanInfo`, and the unused `isDatasynced` key (confirmed via grep — nothing in `lib/` referenced any of them) from `StorageKeys`. It now only has `loggedIn`, `token`, `userId`, `userDetails`, with a doc comment telling future contributors to add project-specific keys here rather than leaving old ones behind. Also fixed the stray inconsistent indentation on that class while in the file.

---

## 2. 🟠 High-priority (will bite every project built on this)

### 2.1 `app_exports.dart` is a single global barrel that re-exports *feature* code — this does not scale ✅ FIXED
Right now `app_exports.dart` exports not just `core/**` but also every file of the `signin` feature (`signin_page.dart`, `signin_viewmodel.dart`, `user_model.dart`, etc.), and even `main.dart`. Every single file in the app — widgets, viewmodels, data sources — imports this one barrel.

This works fine at 1 feature. It actively hurts once you have 15–30 features, for concrete reasons:
- **Name collisions become a certainty, not a risk.** Two features both wanting a class called `Response`, `Params`, `Repository`, `Entity` (which the `create_feature` brick generates by default — see §4) will collide the instant both are exported into the same global namespace.
- **Compile-time blast radius.** Touching any single feature file invalidates the barrel, which invalidates every file in the app that imports it (i.e., everything) — incremental builds get slower as the app grows, not just at brick-generation time but every `hot reload`.
- **No enforced boundaries.** Feature A can reach directly into Feature B's `ViewModel` or datasource because everything is globally exported and nothing signals "this is private to the feature." Clean Architecture's whole point — isolating features — is undermined by a barrel that flattens it back into one namespace.
- The `export_generator` brick literally auto-discovers **every** `.dart` file under `lib/` and appends an export line for it (skipping only `.g.dart`/`.freezed.dart`). There is no allow-list, no "core-only" mode. As the app grows this file will become hundreds of lines and re-generating it will be a normal part of every feature PR.

**Fix (recommended direction):**
- `app_exports.dart` (or better, rename to `core_exports.dart`) should export **only `core/**`** — theming, DI, network, routing, shared widgets/utils. That's the legitimate "things every feature needs" surface.
- Each feature imports its own files with relative imports, and imports `core_exports.dart` for shared infrastructure. If a feature genuinely needs another feature's public API (rare, and a smell), it imports that feature's specific file, not a global grab-bag.
- Update the `export_generator` brick to scan only `lib/core/**` (add a `scope` var, default `lib/core`).

**Resolution — went further than the original recommendation, per direction from the team:** `app_exports.dart` is deleted entirely. There is no umbrella barrel anymore. Instead:
- Every top-level `lib/core/<folder>/` now owns a `<folder>_exports.dart` (`constants_exports.dart`, `di_exports.dart`, `local_storage_exports.dart`, `networks_exports.dart`, `routes_exports.dart`, `services_exports.dart`, `shared_exports.dart`, `theme_exports.dart`, `utils_exports.dart`, `widgets_exports.dart`) that exports its own files plus whatever external package that folder's contents fundamentally depend on (e.g. `theme_exports.dart` exports `google_fonts`, `routes_exports.dart` exports `go_router`, `shared_exports.dart` exports `fpdart`'s `Either`, `widgets_exports.dart` exports `iconsax` + `provider`).
- Every feature owns its own `<feature>_exports.dart` (`features/signin/signin_exports.dart`, `features/splash/splash_exports.dart`) as its public API surface for other features/core files to import. Files *inside* a feature import each other with relative paths instead — no feature imports its own barrel.
- Consuming files now import exactly the `*_exports.dart` files (and, where appropriate, `package:flutter/material.dart` directly) that they actually use — no more single point of blast radius, and cross-feature name collisions are no longer structurally invited.
- Incidentally fixed two footguns while restructuring: renamed `core/theme/theme_utils.dart`'s `ThemeExtension` → `AppTextStyleExtension` (it collided by name with Flutter's own `ThemeExtension` class — previously papered over with `export 'package:flutter/material.dart' hide ThemeExtension;`, now just doesn't collide), and renamed the non-DI `core/networks/network_manager/injection_container.dart` (it only builds the `Dio` client — no DI happens in it) to `dio_client.dart`, since having two same-named `injection_container.dart` files — one real, one not — was an active source of confusion.
- Deleted the `export_generator` brick and its `mason.yaml` entry: its entire purpose (auto-regenerate one flat `app_exports.dart` by scanning all of `lib/`) is exactly the anti-pattern this fix removes, so it had no honest role left to play.
- Updated `create_feature` (the actively-used generator) so every newly scaffolded feature automatically gets its own `<feature>_exports.dart`, and so the DI/router file-surgery steps insert an import of that new file where needed — otherwise every future generated feature would have shipped broken from the moment `app_exports.dart` was deleted. Also updated `flutter_architecture` the same way for consistency, though see §3.5 — that brick has other pre-existing problems independent of this fix.
- Verified with `flutter analyze` (0 errors — only the same 5 pre-existing lint infos as before) and `flutter test` (1 passed, same real smoke test from §1.2, now flowing through the new import structure end-to-end).

### 2.2 Dark mode is advertised but does not work ✅ FIXED
`main.dart` wires `theme: AppThemes.lightTheme` and `darkTheme: AppThemes.darkTheme` — good, both are fully built out in `core/theme/theme.dart`. But `core/theme/theme_controller.dart` is **100% commented out**, and it's written against `GetX` (`GetxController`, `Get.find()`) even though this template is Provider-based everywhere else. There is no live mechanism to toggle theme, persist the choice, or even read one — `MaterialApp.router` doesn't set `themeMode` at all, so it silently defaults to following the OS setting only. A template that ships full light/dark color systems but no working way to switch or persist them is half-finished infrastructure — worse than not having it, because it looks done.

**Fix:** rewrite `ThemeController` as a `ChangeNotifier` (consistent with the rest of the state layer), register it in `injection_container.dart`, read/persist via `LocalStorage`, and wire `themeMode:` in `MaterialApp.router`. This is maybe 30 minutes of work given the theme data already exists.

**Resolution:** `ThemeController` is now a real `ChangeNotifier` (`core/theme/theme_controller.dart`) with `loadTheme()`, `toggleTheme(context)`, `setTheme(ThemeMode)`, and `useSystemTheme()`. It's registered as a DI singleton in `coreDependencies()`, loaded once in `main()` before `runApp` (so there's no flash of the wrong theme), and provided at the root via `ChangeNotifierProvider.value` wrapping `MaterialApp.router`, whose `themeMode:` now reads live from it. Persistence goes through the existing `LocalStorage`/`storage` singleton, keyed by `mode.name` (`'light'`/`'dark'`/`'system'`).

Also added a visible toggle (an `IconButton` with an Iconsax sun/moon icon, top-right of the sign-in screen) so this is demonstrably working rather than just wired plumbing — tapping it flips between light and dark and the choice persists.

One real bug surfaced and fixed while building this: the first draft called `notifyListeners()` *after* `await`ing the secure-storage write. That meant the toggle wouldn't visibly update until the disk write completed, and if the write failed for any reason, the UI would silently never update at all — this is exactly what happened in the widget test, since `flutter_secure_storage` has no platform channel available in a plain widget-test environment, so the write throws and the old code's `notifyListeners()` was never reached. Fixed by notifying immediately on state change and persisting best-effort afterward in a `try/catch` — this is also just better UX in production (an instant toggle, not one that stalls on I/O).

Verified with two widget tests in `test/widget_test.dart`: the existing smoke test, plus a new one that taps the toggle and asserts both `ThemeController.isDarkMode` and the live `MaterialApp`'s `themeMode` flip to dark. `flutter analyze` → 0 errors (same 5 pre-existing lint infos). `flutter test` → 2 passed.

### 2.3 Splash screen exists but is dead code — not reachable
`lib/features/splash/presentation/splash_view.dart` defines `SplashScreen`, and `core/services/splash_services.dart` defines the login-check flow, but `AppRoutes.router` (`core/routes/app_router.dart`) only registers one route: `/signin`. Nothing points `initialLocation` at the splash screen. It's fully-written, disconnected code sitting in the template — dead weight and a trap for whoever assumes "there's already a splash screen, it must be wired up."

Compounding this: `SplashServices.checkLoginStatus()` has a bug even if it *were* wired up —
```dart
if (SessionController().islogin == true) {
  AppNavigator.goNamed(RouteNames.signin);
} else {
  AppNavigator.goNamed(RouteNames.signin);   // same destination either way
}
```
Both branches navigate to the same place. There's no home/dashboard route to branch to yet, which is expected for a template, but the branching logic itself should still be structurally correct (e.g. `RouteNames.home` vs `RouteNames.signin`) so a new dev sees the intended pattern, not a no-op if/else.

**Fix:** either wire the splash screen into the router as `initialLocation` and fix the branch, or delete it until it's finished. Half-wired is worse than absent.

### 2.4 No environment/flavor strategy at all
There's exactly one hardcoded `baseUrl` (see §1.3) and no concept of dev/staging/prod, no `--dart-define`, no `.env`, no Flutter flavors, no build-time config injection. Every real project needs at least dev vs. prod API URLs within the first week. Retrofitting this after 5 features exist means touching every datasource; baking it in now costs almost nothing.

**Fix:** introduce a small `AppConfig`/`EnvConfig` (via `--dart-define` + `String.fromEnvironment`, or `flutter_flavorizr`/native flavors if you want app-icon/name-per-flavor too) that `ApiEndPoints.baseUrl` reads from, with sane local defaults.

### 2.5 No global error handling / crash reporting hook ✅ FIXED
There's no `runZonedGuarded`, no `FlutterError.onError` override, and no integration point for Crashlytics/Sentry. `DioHelper` logs every request/response/error via `debugPrint`-style calls (`prints.dart`) **unconditionally** — not gated behind `kDebugMode`. That means full request bodies, headers (including `Authorization: Bearer <token>`), and response payloads get logged in **release builds** too. That's a real data-leak risk (tokens and PII in device logs / crash log scrapers) and it costs nothing to fix.

**Fix:**
- Wrap the interceptor's `printValue` calls in `if (kDebugMode)`.
- Add a `runZonedGuarded` + `FlutterError.onError` scaffold in `main.dart` with a documented place to plug in Crashlytics/Sentry later.

**Resolution (logging half only):** replaced the hand-rolled `printValue`/`prints.dart` interceptor with [`pretty_dio_logger`](https://pub.dev/packages/pretty_dio_logger), added in `core/networks/network_manager/dio_client.dart`. Critically, the interceptor is now only attached `if (kDebugMode)` — in a release build, `dio.interceptors` never gets the logger at all, so request/response headers and bodies (which can contain the auth token and PII) are never written to device logs in production, closing the leak described above. Deleted `prints.dart` (its only caller) and dropped its export from `networks_exports.dart`. Verified: `flutter analyze` → 0 errors (same 5 pre-existing lint infos), `flutter test` → 2 passed.

**Resolution (crash-reporting half):** `main()` now runs inside `runZonedGuarded`, with `WidgetsFlutterBinding.ensureInitialized()` and `runApp()` both inside the same zone (required — Flutter's guard only catches errors raised within the zone it was called from). Three hooks now cover the whole error surface:
- `FlutterError.onError` — widget build/layout/paint errors.
- `PlatformDispatcher.instance.onError` — errors from outside the Flutter framework (platform channel callbacks, isolate errors) that would otherwise crash the app with zero report.
- The `runZonedGuarded` error callback itself — uncaught errors from async code that isn't awaited anywhere (e.g. a fire-and-forget `Future`).

All three funnel into one `_reportError()` function with a `// TODO: forward to your crash reporter, e.g. FirebaseCrashlytics.instance.recordError(...)` — a single, obvious place to wire up Crashlytics/Sentry/etc. when a real project needs one. Until then, errors are logged via `debugPrint` in debug builds only (`kDebugMode`), so nothing is silently swallowed during development, and nothing spams release-build logs either. Verified: `flutter analyze` → 0 errors (same 5 pre-existing lint infos), `flutter test` → 2 passed (the test suite pumps `MyApp` directly rather than calling `main()`, so it's unaffected by this change, as expected).

### 2.6 `DioHelper` error handling is inconsistent between verbs
- `deleteApi`'s `on DioException` branch calls `_handleDioError(error)` (which always throws) but **does not `rethrow`**, and its generic `catch (error)` returns `null` instead of propagating. Every other verb (`get/post/put/patch`) rethrows properly. A `delete` call that fails will silently return `null` instead of surfacing the error to the repository/usecase layer — callers can't distinguish "delete succeeded with empty body" from "delete failed."
- `sendMultipartRequest`'s `on DioException` branch has the same gap (no `rethrow` after `_handleDioError`), while its generic `catch` does rethrow. Two different swallow-behaviors in the same file.

**Fix:** make every verb behave identically — `_handleDioError` already always throws, so each catch block just needs `rethrow` after it, consistently, everywhere.

### 2.7 `CustomTextFormField` forces `TextCapitalization.words` on every field, unconditionally
This isn't parameterized — it's hardcoded in the widget. It's visibly wrong on the template's own sign-in page: the **email field** auto-capitalizes the first letter as you type. This is a real, user-facing bug in the one screen the template ships, not a hypothetical.

**Fix:** add a `textCapitalization` parameter (default `TextCapitalization.none`), and set it explicitly per field type in the generated forms.

### 2.8 UI kit bypasses the theme system it defines
`core/theme/theme.dart` carefully defines `elevatedButtonThemeData`, `inputDecorationTheme`, etc. — but `CustomButton` and `CustomTextFormField` don't use them. `CustomButton` builds its own `ElevatedButton.styleFrom(...)` inline with a hardcoded `Colors.white` text/icon color and calls `GoogleFonts.roboto()` directly instead of reading `Theme.of(context).textTheme`. Net effect: there are **two independent sources of truth** for button appearance. Changing `AppColors.primary` updates the theme's button style, but not necessarily every place `CustomButton` is used with its own defaults, and rebranding a cloned project means hunting through widget defaults *and* the theme file.

**Fix:** have `CustomButton`/`CustomTextFormField` pull from `Theme.of(context)` for anything that already has a theme extension (colors, text styles) and only accept overrides as optional parameters. The theme file should be the only place brand colors are declared.

### 2.9 `LoadingIndicator` branches on `Platform.isAndroid`, which crashes on web
```dart
Platform.isAndroid ? CircularProgressIndicator(...) : CupertinoActivityIndicator(...)
```
`dart:io`'s `Platform` throws on web builds (`Platform._operatingSystem` is unsupported there). The project has a `web/` folder checked in, implying web is a target — but this widget, used via `CustomButton`'s loading state, will crash the moment someone runs the template with `flutter run -d chrome`.

**Fix:** use `kIsWeb` first, or better, `Theme.of(context).platform` / the `flutter/foundation.dart` `defaultTargetPlatform`, which is web-safe.

---

## 3. 🟠 The bricks (code generators) — the part meant to make this scalable

This is the section I'd prioritize highest after the blockers, since "bricks make new pages/features easy" is the whole scalability pitch of this template, and right now they're the least trustworthy part of it.

### 3.1 `create_feature`'s name-casing helpers are buggy for anything but already-snake_case input
`_toPascalCase` splits only on `_` and does `word[0].toUpperCase() + word.substring(1).toLowerCase()`. Feed it a feature name typed as `userProfile` (very natural thing to type) and you get **`Userprofile`** — it force-lowercases the rest of the string, mangling the "Profile" part. `_toSnakeCase` has the mirror problem: it works for camelCase input but does nothing useful for space-separated input. Since the brick prompt's example text literally says `"e.g., signin, home, profile"` (single words), this mostly hides the bug — but the first multi-word feature name (`user profile`, `orderHistory`, `OrderHistory`) will generate a class named wrong, and nothing catches it.

**Fix:** either use Mason's own built-in case-conversion helpers in a proper `__brick__` + `mustache` template (`{{#pascalCase}}{{name}}{{/pascalCase}}`, `{{#snakeCase}}{{name}}{{/snakeCase}}`) instead of hand-rolled functions, or at minimum fix the helpers to handle camelCase/PascalCase/space/hyphen input, and add a unit test for them (bricks currently have zero tests).

### 3.2 `create_feature` and `flutter_architecture` don't use Mason templating at all — they hand-write files via string interpolation in `post_gen.dart`
Every other serious Mason brick puts its file skeletons under `__brick__/` and lets Mason do variable substitution. Here, both `create_feature` and `flutter_architecture` construct entire Dart source files as string literals inside the hook script itself. This works, but it means:
- No `mason test` / golden-output testing is realistically possible.
- Any template tweak requires editing Dart string-concatenation code instead of editing a `.dart` file that looks like normal Dart (worse ergonomics, easier to introduce syntax errors that only surface at generation time).
- `asset_generator` and `export_generator` *do* follow the conventional `__brick__` pattern — so the four bricks in this repo don't even follow one convention internally.

**Fix:** migrate `create_feature` to a real `__brick__/{{fileName}}/...` template tree. This is the standard, idiomatic way to write Mason bricks and it's what other engineers will expect if they've used Mason before.

### 3.3 `create_feature`'s generated feature is stylistically inconsistent with the hand-written `signin` feature that ships as the example
The brick generates `XResponse`/`XParams` plain classes with manual `toJson`/`fromJson`, while the real `signin` feature uses `freezed` + `json_serializable` (`login_user.dart`, `user_model.dart`) — a dependency the project already has and pays the build_runner cost for. A new dev looking at the one real example (`signin`) and then generating a new feature will get code in a **different style** than the example they just learned from. Pick one pattern (I'd keep freezed, since it's already a dependency and gives you `copyWith`/equality for free) and make the brick and the hand-written example match.

Also: the generated `usecase`/`repository` don't route through `domain/entities` at all — the brick creates an `Entity` file (§ "created but not used", per the code's own comment) purely as a checkbox, while the actual data flow uses the `Response` model directly end-to-end. If entities aren't part of the real pattern, stop generating them — dead ceremony is worse than no ceremony.

### 3.4 `flutter_architecture` ships **older** package versions than the template it's bootstrapping
Inside `bricks/flutter_architecture/hooks/post_gen.dart`, the packages it would add to a fresh `pubspec.yaml` are:
```
provider: ^6.1.1
get_it: ^7.6.7
go_router: ^13.0.0
```
But the template's actual `pubspec.yaml` (the one this brick is supposedly modeled on) uses `get_it: ^9.2.0` and `go_router: ^17.0.1` — two and four major versions newer, respectively. If someone runs this brick against an already-set-up project (or a project using the current template's DI/router code, which calls GetIt/GoRouter APIs from the newer majors), it can pull in an incompatible older major version and break the build. This looks like the brick was written early and never updated when the main template's dependencies were bumped.

**Fix:** keep brick-injected dependency versions in lockstep with the root `pubspec.yaml` — ideally by having a single source of truth (a script or CI check that fails if they drift) rather than two independently-maintained version lists.

### 3.5 `flutter_architecture` isn't a general "architecture" generator — it's a hardcoded "signin" bootstrapper
There's no `vars:` section (the `brick.yaml` even comments `# No vars section here`), and the hook hardcodes `featureName = 'signin'` and writes an entire sign-in feature with a fixed name every time. That's not "generate a Clean Architecture skeleton for a new project" — it's "recreate the exact same signin feature that's already in the template." Given that cloning the repo already gives you a working `signin` feature, this brick is largely redundant with `git clone` itself, and its name overpromises what it does.

**Fix:** either (a) rework it to genuinely scaffold just the *core* skeleton (routes, DI, core folders) with no hardcoded business feature, letting `create_feature` add the first real feature, or (b) rename it to something honest like `bootstrap_example_feature` so nobody expects it to be a general architecture tool.

### 3.6 Brick-driven file surgery on `route_names.dart` / `route_paths.dart` / `app_router.dart` / `injection_container.dart` is done with manual string search + brace-counting, not an AST or marker-based approach
`_updateDependencyInjection` finds where to insert a new DI function by manually counting `{`/`}` characters per line to detect "function end" — this breaks the moment a string literal inside that file contains a stray brace, or if two features are generated back-to-back before the file is re-read from disk in a batch script. `_updateRoutes` similarly does `content.indexOf('routes: [')` / `lastIndexOf('}')`-style substring surgery. It works for the current, simple file shapes, but it's inherently fragile as those files grow (e.g., once someone adds route guards, nested routes, or comments near the insertion point).

Also worth noting: none of the brick-generated file writes run `dart format` afterward, so accumulated generations will drift from the project's formatting standard over time.

**Fix:** use marker comments (`// GENERATED_ROUTES_START` / `_END`) as stable insertion anchors instead of brace-counting, and pipe generated/modified files through `dart format` (or at minimum `dart_style`'s formatter API) as the last step of every hook.

---

## 4. 🟡 Medium — architecture, state, and organization debt

### 4.1 Utility surface area is enormous and mostly unused — classic kitchen-sink bloat
`core/utils/widget_utils.dart` alone is ~1,190 lines: generic wrapper widgets (`withPadding`, `withRotation`, `withGradient`, `ShimmerLoading`, `ResponsiveBuilder`, `ScrollToHide`, `AsyncBuilder`, `StreamBuilderWrapper`, a whole `PasswordStrengthIndicator` widget with a demo `ToastExamplesScreen` baked into `apptoast_utils.dart`...). A quick sample of it turned up real bugs no one would notice because nothing in the app calls these:
- `withTooltip({... double? height})` does `constraints: BoxConstraints(minHeight: height!)` — a `!` on an optional parameter with no default. Call it without `height` (which the signature invites) and it throws a null-check error at runtime.
- `ScrollToHide` wraps `widget.child` in a `Wrap` inside an `AnimatedContainer` whose height it forces to `0` to "hide" — `Wrap` doesn't clip its children, so this almost certainly doesn't visually hide anything; it just constrains the container while the child likely still paints/overflows.

None of this is exercised by the one real screen in the template, so these bugs are invisible until someone actually reaches for the helper — at which point it looks like *their* bug, not the template's.

**Why it matters for "scalable base template":** a new developer's first experience of this codebase is an intimidating wall of helpers, most of which are untested and some of which are broken. That's the opposite of the "flexible and easy to build on" goal. A smaller, curated, *tested* utility set that people actually reach for is more valuable than an exhaustive one nobody trusts.

**Fix:** audit what's actually used across your last 2–3 real projects built from this template, keep that, delete the rest (or move it to a separate optional "kitchen sink" package that's opt-in, not force-exported into every file via the barrel). Add widget tests for whatever survives the cut.

### 4.2 `apptoast_utils.dart` ships a full demo screen (`ToastExamplesScreen`) as production code
It's a reasonable thing to have *somewhere* (as a Storybook-style reference), but it's currently a first-class exported class in the barrel, shipping in every app's release build. Move demo/reference screens to a `example/` or dev-only route, not `core/utils/`.

### 4.3 `AppConstants` is an empty placeholder class, exported globally
`core/constants/app_conts.dart` is just `class AppConstants {}`. Harmless, but also: the file name typo (`app_conts` vs `app_constants`) will get copy-pasted forward into every project cloned from this template. Fix the name now while it costs nothing.

### 4.4 No repository/datasource-level caching or offline strategy
`base_datasource.dart` and `base_repository.dart` are clean pass-throughs to the network with no caching layer, no offline-first consideration, and `internet_connection_checker` is a dependency that isn't actually wired into `DioHelper` or `BaseRepository` anywhere I found — it's in `pubspec.yaml` but unused. Either use it (e.g., check connectivity before firing requests and throw a friendlier `NoInternetException` proactively, rather than only reactively via `DioExceptionType.connectionError`) or drop the dependency.

### 4.5 `SessionController` mixes responsibilities and has a naming footgun
`SessionController.getUserDetails` is a **field**, not a method — the name reads like a verb/getter but it's a mutable public field. `SessionController().getUserDetails = UserModel.fromJson(...)` inside `getUserfromSharedpref()` mutates it via a fresh `SessionController()` — but since it's a singleton (`factory SessionController() => _session`) that's fine, but the inconsistent mixing of `SessionController.instance` (used in `signin_viewmodel.dart`) vs `SessionController()` (used internally) for the same singleton is confusing — pick one access pattern and use it everywhere.

Also: `getUserfromSharedpref()` is a misleading name — nothing here uses `SharedPreferences`; storage is `flutter_secure_storage`. Leftover naming from an earlier iteration of the template.

### 4.6 No `Either`-aware UI state contract for lists/pagination
`UseCaseExecutor` (in `execute_usecase.dart`) is a nice, well-built mixin — genuinely one of the better pieces of this codebase (automatic loading state + toast-on-error + no `BuildContext` needed). But it's designed for single-request/single-result flows only. There's no pattern yet for paginated lists (very common — nearly every real app has at least one list screen) — no `PagingController`-equivalent, no "loading more" state. Given how much of the rest of the template anticipates future features, it's worth adding this now, once, well, rather than every feature reinventing pagination state.

### 4.7 `route_names.dart` / `route_paths.dart` are hand-maintained parallel string constants
Every route needs an entry in both files kept in sync manually (or via the brittle brick surgery in §3.6). This isn't wrong at 1 route, but as routes grow, consider whether `go_router`'s typed-route codegen (`go_router_builder`) is worth adopting now, before there are 20 hand-synced route pairs to migrate later.

### 4.8 No `.env`/secrets handling story, and `flutter_secure_storage` is the only "security" primitive present
There's no guidance for API keys, no `--dart-define` scaffolding tying into §2.4, and no note about certificate pinning for production apps that need it. Not mandatory to build now, but worth at least a documented decision ("we use `--dart-define`, here's the pattern") so every project doesn't reinvent it.

---

## 5. 🟢 Low / polish

- **`analysis_options.yaml`** only pulls in `flutter_lints` defaults with nothing added — for a shared template, consider a stricter rule set (`prefer_const_constructors`, `always_use_package_imports` or consistently *not* — the codebase currently mixes relative (`../../app_exports.dart`) and would-be package imports; pick one and lint for it).
- **Mixed relative-import depths** (`../../../../app_exports.dart` in feature files) are fragile to move files around; consider switching to `package:flutter_template/...` absolute imports project-wide (and make sure the brick generators emit the same style).
- **`README.md`** is just a 10-step CLI cheat-sheet, no explanation of the architecture, folder conventions, how DI/routing/error-handling work, or how the bricks fit together. For a template meant to onboard other devs, this needs a real "Getting Started" + "Architecture" doc — this review can seed that.
- **`mason-lock.json`** has an absolute local path baked in (`D:/flutter projects/Flutter-Template/bricks/...`) pointing at a specific machine's folder name (note: different casing/name than this repo, `Flutter-Template` vs `Flutter-Template-1`) — this will not resolve on any other machine. `mason-lock.json` should either not be committed, or bricks should be referenced by git/path relative to the repo, not an absolute local path.
- **`CustomButton.fontsize`** is typed `int` and immediately converted `.toDoubleOrNull` — just make it `double` and drop the pointless conversion.
- **Inconsistent whitespace** in `storage.dart` (`   static const String selectedSector` has extra leading spaces) — minor, but `dart format` isn't being enforced (no CI, no pre-commit hook) so these creep in.
- **No CI at all** — no GitHub Actions running `flutter analyze` / `flutter test` on push. Given the compile-ambiguity bug in §1.1 and the broken test in §1.2 have been sitting in the repo, CI would have caught both on day one.

---

## 6. What's actually good — keep this

To be fair, since the ask was to be honest in both directions:

- **`UseCaseExecutor` mixin** (`execute_usecase.dart`) is a well-designed piece of infrastructure: automatic loading/error/success state, no `BuildContext` threading needed for toasts, clean `Either`-based folding. This is the kind of thing worth keeping and building the rest of the state pattern around.
- **`Either<AppException, T>` end-to-end** (datasource → repository → usecase → viewmodel) is a coherent, consistently-applied error-handling contract. Good discipline.
- **Theme-aware `BuildContext` extensions** (`theme_utils.dart`) — `context.primary`, `context.textPrimary`, `context.bodyMedium`, etc. — is a genuinely pleasant, low-friction API for consuming theme in widgets. The problem isn't this file, it's that some widgets (§2.8) don't use it consistently yet.
- **`BaseRemoteDatasource`**'s generic `get/post/put/patch/delete` + typed `parser` callback is a good abstraction that keeps datasource implementations (like `RemoteSigninDataSourceImpl`) down to a few lines each.
- **DI registration lifetimes are correct**: datasources/repositories/usecases as lazy singletons, ViewModels as factories (so each screen gets a fresh one, correctly scoped to its `ChangeNotifierProvider`). This is exactly right and easy to get wrong.
- **The `create_feature` / DI auto-wiring / route auto-wiring idea itself is the right ambition** — automatically wiring a new feature into routes and DI so a dev only writes business logic is genuinely valuable for velocity. The execution needs hardening (§3), but the concept is worth keeping and investing in, not abandoning.

---

## 7. Suggested priority order

1. **Fix the blockers (§1)** — these are quick (a few hours total) and currently undermine trust in the template the moment anyone digs in.
2. **Fix §2.1 (barrel export scope) and §2.8 (theme bypass)** before writing any more features on top of this — every feature added after these are fixed is cheaper; every feature added before costs migration work later.
3. **Harden the bricks (§3)** — this is the multi-day investment, but it's the piece that actually delivers on "flexible and scalable... easy to make pages and features."
4. **Wire environment config + global error handling (§2.4, §2.5)** — cheap now, expensive to retrofit across N features later.
5. Everything in §4/§5 can be tackled incrementally as real features get built, using the first real non-signin feature as the forcing function to validate the fixes.

Happy to turn any section of this into actual PRs — I'd start with §1 and §2.1 since they're both fast and unblock everything downstream.
