# Flutter Template — Senior Review & Improvement Plan

**Reviewer stance:** honest, deep pass over every layer of `lib/`, the `bricks/` code generators, and project config. Goal: turn this into a template we can confidently clone for every new client project.

**Status:** the original review found four compile/data-integrity blockers and six high-priority issues. All four blockers and four of the six high-priority issues have since been fixed and verified (`flutter analyze` clean, `flutter test` passing) — see git history for details: the ambiguous-extension compile bug, the broken default test, the leaked production API URL and leftover client-specific storage keys, the global `app_exports.dart` barrel (replaced with per-folder/per-feature export files), the non-functional dark-mode toggle, missing global error handling, and inconsistent `DioHelper` error handling are all resolved. What's below is what's left.

---

## 0. How to read this

- 🔴 **Blocker** — breaks builds/tests or ships real security/data risk. Fix before this is used again.
- 🟠 **High** — will bite every project cloned from this template (bugs, inconsistency, missing infra).
- 🟡 **Medium** — quality/scalability debt. Fine short-term, expensive if we grow features first and fix later.
- 🟢 **Low / polish** — nice-to-have, sequencing, naming.

Each item has: what I found → why it matters → what to do. Numbering is kept stable across edits (so "fix 2.8" still means the same thing tomorrow) — resolved items are removed rather than renumbered, which is why the sequence below has gaps.

---

## 2. 🟠 High-priority (will bite every project built on this)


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

This is the section I'd prioritize highest, since "bricks make new pages/features easy" is the whole scalability pitch of this template, and right now they're the least trustworthy part of it.

### 3.1 `create_feature`'s name-casing helpers are buggy for anything but already-snake_case input
`_toPascalCase` splits only on `_` and does `word[0].toUpperCase() + word.substring(1).toLowerCase()`. Feed it a feature name typed as `userProfile` (very natural thing to type) and you get **`Userprofile`** — it force-lowercases the rest of the string, mangling the "Profile" part. `_toSnakeCase` has the mirror problem: it works for camelCase input but does nothing useful for space-separated input. Since the brick prompt's example text literally says `"e.g., signin, home, profile"` (single words), this mostly hides the bug — but the first multi-word feature name (`user profile`, `orderHistory`, `OrderHistory`) will generate a class named wrong, and nothing catches it.

**Fix:** either use Mason's own built-in case-conversion helpers in a proper `__brick__` + `mustache` template (`{{#pascalCase}}{{name}}{{/pascalCase}}`, `{{#snakeCase}}{{name}}{{/snakeCase}}`) instead of hand-rolled functions, or at minimum fix the helpers to handle camelCase/PascalCase/space/hyphen input, and add a unit test for them (bricks currently have zero tests).

### 3.2 `create_feature` and `flutter_architecture` don't use Mason templating at all — they hand-write files via string interpolation in `post_gen.dart`
Every other serious Mason brick puts its file skeletons under `__brick__/` and lets Mason do variable substitution. Here, both `create_feature` and `flutter_architecture` construct entire Dart source files as string literals inside the hook script itself. This works, but it means:
- No `mason test` / golden-output testing is realistically possible.
- Any template tweak requires editing Dart string-concatenation code instead of editing a `.dart` file that looks like normal Dart (worse ergonomics, easier to introduce syntax errors that only surface at generation time).
- `asset_generator` *does* follow the conventional `__brick__` pattern — so the bricks in this repo don't even follow one convention internally.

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

- **`analysis_options.yaml`** only pulls in `flutter_lints` defaults with nothing added — for a shared template, consider a stricter rule set (`prefer_const_constructors`, `always_use_package_imports` or consistently *not* — the codebase mixes relative imports (e.g. `../../../../core/theme/theme_exports.dart`) with would-be package imports; pick one and lint for it).
- **Mixed relative-import depths** (e.g. `../../../../core/...` in feature files) are fragile to move files around; consider switching to `package:flutter_template/...` absolute imports project-wide (and make sure the brick generators emit the same style).
- **`README.md`** is just a 10-step CLI cheat-sheet, no explanation of the architecture, folder conventions, how DI/routing/error-handling work, or how the bricks fit together. For a template meant to onboard other devs, this needs a real "Getting Started" + "Architecture" doc — this review can seed that.
- **`mason-lock.json`** has an absolute local path baked in (`D:/flutter projects/Flutter-Template/bricks/...`) pointing at a specific machine's folder name (note: different casing/name than this repo, `Flutter-Template` vs `Flutter-Template-1`) — this will not resolve on any other machine. `mason-lock.json` should either not be committed, or bricks should be referenced by git/path relative to the repo, not an absolute local path.
- **`CustomButton.fontsize`** is typed `int` and immediately converted `.toDoubleOrNull` — just make it `double` and drop the pointless conversion.
- **No CI at all** — no GitHub Actions running `flutter analyze` / `flutter test` on push. Several of the already-fixed blockers (the compile-ambiguity bug, the broken default test) would have been caught on day one by CI. Worth adding now that there's a real test to run.

---

## 6. What's actually good — keep this

To be fair, since the ask was to be honest in both directions:

- **`UseCaseExecutor` mixin** (`execute_usecase.dart`) is a well-designed piece of infrastructure: automatic loading/error/success state, no `BuildContext` threading needed for toasts, clean `Either`-based folding. This is the kind of thing worth keeping and building the rest of the state pattern around.
- **`Either<AppException, T>` end-to-end** (datasource → repository → usecase → viewmodel) is a coherent, consistently-applied error-handling contract. Good discipline.
- **Theme-aware `BuildContext` extensions** (`theme_utils.dart`) — `context.primary`, `context.textPrimary`, `context.bodyMedium`, etc. — is a genuinely pleasant, low-friction API for consuming theme in widgets. The problem isn't this file, it's that some widgets (§2.8) don't use it consistently yet.
- **`BaseRemoteDatasource`**'s generic `get/post/put/patch/delete` + typed `parser` callback is a good abstraction that keeps datasource implementations (like `RemoteSigninDataSourceImpl`) down to a few lines each.
- **DI registration lifetimes are correct**: datasources/repositories/usecases as lazy singletons, ViewModels as factories (so each screen gets a fresh one, correctly scoped to its `ChangeNotifierProvider`). This is exactly right and easy to get wrong.
- **The `create_feature` / DI auto-wiring / route auto-wiring idea itself is the right ambition** — automatically wiring a new feature into routes and DI so a dev only writes business logic is genuinely valuable for velocity. The execution needs hardening (§3), but the concept is worth keeping and investing in, not abandoning.
- **The per-folder/per-feature export files** (added while fixing §2.1) give a clean, low-friction pattern going forward: every new core folder or feature just needs one `_exports.dart` alongside it, and `create_feature` now generates that automatically for new features.

---

## 7. Suggested priority order (remaining work)

1. **§2.3, §2.7, §2.8, §2.9** — small, independent, high-value fixes on the one real screen the template ships (dead splash screen, capitalization bug, theme bypass, web crash). None of these depend on each other; any order is fine.
2. **§2.4 (environment/flavor config)** — do this before more features get added; retrofitting later means touching every datasource.
3. **Harden the bricks (§3)** — the multi-day investment, but it's the piece that actually delivers on "flexible and scalable... easy to make pages and features."
4. **§4 / §5** — tackle incrementally as real features get built, using the first real non-signin feature as the forcing function to validate the fixes.

Happy to turn any remaining section into actual PRs — say the section/issue number and I'll implement and verify it the same way as everything fixed so far.
