# Flutter Template — Senior Review & Improvement Plan

**Reviewer stance:** honest, deep pass over every layer of `lib/`, the `bricks/` code generators, and project config. Goal: turn this into a template we can confidently clone for every new client project.

**Status (re-audited 2026-08-19):** the original review found four compile/data-integrity blockers and nine high-priority issues; all four blockers and seven of the nine high-priority issues have been fixed and verified (`flutter analyze` clean, `flutter test` passing) — see git history for details. Two high-priority issues were removed from this doc without being fixed in code and are **still open**:
- **Splash screen still unwired** — and it's actually gotten a bit worse since the last audit: a real `lib/features/splash/` feature (`SplashScreen`, `splash_exports.dart`) was added, but it is never referenced from `core/routes/app_router.dart` or anywhere else — it's dead code sitting alongside the dead-branch bug it was presumably meant to fix. `app_router.dart` still only registers a single route (`signin`), and `core/services/splash_services.dart`'s `checkLoginStatus()` still has both its `if` and `else` branches call `AppNavigator.goNamed(RouteNames.signin)` — a no-op login check.
- **No environment/flavor strategy** — `ApiEndPoints.baseUrl` in `core/constants/api_endpoints.dart` is still a hardcoded placeholder. A doc-comment was added acknowledging the gap, but no `.env`/`--dart-define`/flavor mechanism exists.

Everything in §3 (bricks) and §4/§5 (medium/polish) below was re-verified against current code as of this audit and remains open unless marked otherwise. Hardening the bricks (§3) is still the biggest remaining lever on the "scalable base template" goal.

---

## 0. How to read this

- 🔴 **Blocker** — breaks builds/tests or ships real security/data risk. Fix before this is used again.
- 🟠 **High** — will bite every project cloned from this template (bugs, inconsistency, missing infra).
- 🟡 **Medium** — quality/scalability debt. Fine short-term, expensive if we grow features first and fix later.
- 🟢 **Low / polish** — nice-to-have, sequencing, naming.

Each item has: what I found → why it matters → what to do. Numbering is kept stable across edits (so "fix 3.4" still means the same thing tomorrow) — resolved items are removed rather than renumbered, which is why the sequence below has gaps. Note: an item disappearing from this doc means someone decided to stop tracking it here — it does **not** by itself mean the underlying issue was fixed in code. Verify against the codebase (or ask) before assuming something removed from this list is actually resolved.

---

## 3. 🟠 The bricks (code generators) — the part meant to make this scalable

This is the section I'd prioritize highest, since "bricks make new pages/features easy" is the whole scalability pitch of this template, and right now they're the least trustworthy part of it.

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
But the template's actual `pubspec.yaml` (the one this brick is supposedly modeled on) now uses `provider: ^6.1.5+1`, `get_it: ^9.2.0`, and `go_router: ^17.0.1` — get_it is 2 major versions behind, go_router 4 majors behind, and the gap has only grown since the last audit. If someone runs this brick against an already-set-up project (or a project using the current template's DI/router code, which calls GetIt/GoRouter APIs from the newer majors), it can pull in an incompatible older major version and break the build. This looks like the brick was written early and never updated when the main template's dependencies were bumped.

**Fix:** keep brick-injected dependency versions in lockstep with the root `pubspec.yaml` — ideally by having a single source of truth (a script or CI check that fails if they drift) rather than two independently-maintained version lists.

### 3.5 `flutter_architecture` isn't a general "architecture" generator — it's a hardcoded "signin" bootstrapper
There's no `vars:` section (the `brick.yaml` even comments `# No vars section here`), and the hook hardcodes `featureName = 'signin'` and writes an entire sign-in feature with a fixed name every time. That's not "generate a Clean Architecture skeleton for a new project" — it's "recreate the exact same signin feature that's already in the template." Given that cloning the repo already gives you a working `signin` feature, this brick is largely redundant with `git clone` itself, and its name overpromises what it does. (Note: `create_feature` was migrated off hand-written string interpolation to a real `__brick__` + mustache template tree, resolving the old §3.2 — `flutter_architecture` was deliberately left on string interpolation for now, since it's this hardcoded-signin problem that needs deciding first; templating a generator that's slated for rework/rename would be wasted effort.)

**Fix:** either (a) rework it to genuinely scaffold just the *core* skeleton (routes, DI, core folders) with no hardcoded business feature, letting `create_feature` add the first real feature, or (b) rename it to something honest like `bootstrap_example_feature` so nobody expects it to be a general architecture tool.

### 3.6 Brick-driven file surgery on `route_names.dart` / `route_paths.dart` / `app_router.dart` / `injection_container.dart` is done with manual string search + brace-counting, not an AST or marker-based approach
`_updateDependencyInjection` finds where to insert a new DI function by manually counting `{`/`}` characters per line to detect "function end" — this breaks the moment a string literal inside that file contains a stray brace, or if two features are generated back-to-back before the file is re-read from disk in a batch script. `_updateRoutes` similarly does `content.indexOf('routes: [')` / `lastIndexOf('}')`-style substring surgery. It works for the current, simple file shapes, but it's inherently fragile as those files grow (e.g., once someone adds route guards, nested routes, or comments near the insertion point).

Also worth noting: none of the brick-generated file writes run `dart format` afterward, so accumulated generations will drift from the project's formatting standard over time.

**Fix:** use marker comments (`// GENERATED_ROUTES_START` / `_END`) as stable insertion anchors instead of brace-counting, and pipe generated/modified files through `dart format` (or at minimum `dart_style`'s formatter API) as the last step of every hook.

---

## 4. 🟡 Medium — architecture, state, and organization debt

### 4.1 Utility surface area is enormous and mostly unused — classic kitchen-sink bloat
`core/utils/widget_utils.dart` alone is 1,192 lines: generic wrapper widgets (`withPadding`, `withRotation`, `withGradient`, `ShimmerLoading`, `ResponsiveBuilder`, `ScrollToHide`, `AsyncBuilder`, `StreamBuilderWrapper`, a whole `PasswordStrengthIndicator` widget with a demo `ToastExamplesScreen` baked into `apptoast_utils.dart`...). A quick sample of it turned up real bugs no one would notice because nothing in the app calls these:
- `withTooltip` (`widget_utils.dart:62-69`) does `constraints: BoxConstraints(minHeight: height!)` (line 66) — a `!` on an optional `double? height` parameter with no default. Call it without `height` (which the signature invites) and it throws a null-check error at runtime.
- `ScrollToHide`/`_ScrollToHideState` (`widget_utils.dart:1023-1079`) wraps `widget.child` in a `Wrap` inside an `AnimatedContainer` whose height it forces to `0` to "hide" (line 1072-1078) — `Wrap` doesn't clip its children, so this almost certainly doesn't visually hide anything; it just constrains the container while the child likely still paints/overflows.

None of this is exercised by the one real screen in the template, so these bugs are invisible until someone actually reaches for the helper — at which point it looks like *their* bug, not the template's.

**Why it matters for "scalable base template":** a new developer's first experience of this codebase is an intimidating wall of helpers, most of which are untested and some of which are broken. That's the opposite of the "flexible and easy to build on" goal. A smaller, curated, *tested* utility set that people actually reach for is more valuable than an exhaustive one nobody trusts.

**Fix:** audit what's actually used across your last 2–3 real projects built from this template, keep that, delete the rest (or move it to a separate optional "kitchen sink" package that's opt-in, not force-exported into every file via the barrel). Add widget tests for whatever survives the cut.

### 4.2 `apptoast_utils.dart` ships a full demo screen (`ToastExamplesScreen`) as production code
It's a reasonable thing to have *somewhere* (as a Storybook-style reference), but it's currently a first-class exported class in the barrel, shipping in every app's release build. Move demo/reference screens to a `example/` or dev-only route, not `core/utils/`.

### 4.3 `AppConstants` is an empty placeholder class, exported globally
`core/constants/app_conts.dart` is just `class AppConstants {}`. Harmless, but also: the file name typo (`app_conts` vs `app_constants`) will get copy-pasted forward into every project cloned from this template. Fix the name now while it costs nothing.

### 4.4 No repository/datasource-level caching or offline strategy
`base_datasource.dart` and `base_repository.dart` are clean pass-throughs to the network with no caching layer, no offline-first consideration, and `internet_connection_checker` is a dependency that isn't actually wired into `DioHelper` or `BaseRepository` anywhere I found — it's in `pubspec.yaml` but unused. Either use it (e.g., check connectivity before firing requests and throw a friendlier `NoInternetException` proactively, rather than only reactively via `DioExceptionType.connectionError`) or drop the dependency.

### 4.5 `SessionController` (`lib/core/services/session_manager.dart`) mixes responsibilities and has a naming footgun
`getUserDetails` (line 7: `UserModel getUserDetails = UserModel();`) is a **field**, not a method — the name reads like a verb/getter but it's a mutable public field, mutated directly elsewhere in the same file. Access to the singleton is inconsistent across the codebase: `signin_viewmodel.dart` uses `SessionController.instance.saveUserInStorage(...)` while `splash_services.dart` uses `SessionController().getUserfromSharedpref()` / `SessionController().islogin` for the same underlying singleton — pick one access pattern (`.instance` or the bare factory constructor) and use it everywhere.

Also: `getUserfromSharedpref()` is a misleading name — nothing here uses `SharedPreferences`; storage goes through `flutter_secure_storage` (`core/local_storage/storage.dart`). Leftover naming from an earlier iteration of the template.

### 4.6 No `Either`-aware UI state contract for lists/pagination
`UseCaseExecutor` (in `execute_usecase.dart`) is a nice, well-built mixin — genuinely one of the better pieces of this codebase (automatic loading state + toast-on-error + no `BuildContext` needed). But it's designed for single-request/single-result flows only. There's no pattern yet for paginated lists (very common — nearly every real app has at least one list screen) — no `PagingController`-equivalent, no "loading more" state. Given how much of the rest of the template anticipates future features, it's worth adding this now, once, well, rather than every feature reinventing pagination state.

### 4.7 `route_names.dart` / `route_paths.dart` are hand-maintained parallel string constants
Every route needs an entry in both files kept in sync manually (or via the brittle brick surgery in §3.6). This isn't wrong at 1 route, but as routes grow, consider whether `go_router`'s typed-route codegen (`go_router_builder`) is worth adopting now, before there are 20 hand-synced route pairs to migrate later.

### 4.8 No `.env`/secrets handling story, and `flutter_secure_storage` is the only "security" primitive present
There's no guidance for API keys, no `--dart-define` scaffolding, and no note about certificate pinning for production apps that need it. Not mandatory to build now, but worth at least a documented decision ("we use `--dart-define`, here's the pattern") so every project doesn't reinvent it.

---

## 5. 🟢 Low / polish

- **`analysis_options.yaml`** only pulls in `flutter_lints` defaults with nothing added — for a shared template, consider a stricter rule set (`prefer_const_constructors`, `always_use_package_imports` or consistently *not* — the codebase mixes relative imports (e.g. `../../../../core/theme/theme_exports.dart`) with would-be package imports; pick one and lint for it).
- **Mixed relative-import depths** (e.g. `../../../../core/...` in feature files) are fragile to move files around; consider switching to `package:flutter_template/...` absolute imports project-wide (and make sure the brick generators emit the same style).
- **`README.md`** is just a 10-step CLI cheat-sheet, no explanation of the architecture, folder conventions, how DI/routing/error-handling work, or how the bricks fit together. For a template meant to onboard other devs, this needs a real "Getting Started" + "Architecture" doc — this review can seed that.
- **`mason-lock.json`** has an absolute local path baked in (`D:/flutter projects/Flutter-Template/bricks/...`) pointing at a specific machine's folder name (note: different casing/name than this repo, `Flutter-Template` vs `Flutter-Template-1`) — this will not resolve on any other machine. `mason-lock.json` should either not be committed, or bricks should be referenced by git/path relative to the repo, not an absolute local path.
- ~~**`CustomButton.fontsize`** is typed `int`...~~ **Resolved** — `CustomButton` now takes a nullable `double? fontSize` with no conversion. However the same anti-pattern still exists elsewhere: **`CustomTextFormField.labelFontSize`** (`core/widgets/custom_textfield.dart:23`, defaulted to `16`) is typed `int` and converted via `.toDouble()` at the two call sites that feed it into a `TextStyle(fontSize: ...)`. Same fix: make it `double?`.
- **`dio_helper.dart` imports `http_parser` without declaring it** — `flutter analyze` flags `depend_on_referenced_packages` at `core/networks/network_manager/dio_helper.dart:4`; `http_parser` is only present transitively, not as a direct `pubspec.yaml` dependency. Add it explicitly or stop depending on its API directly.
- **No CI at all** — no GitHub Actions running `flutter analyze` / `flutter test` on push. Several of the already-fixed blockers (the compile-ambiguity bug, the broken default test) would have been caught on day one by CI. Worth adding now that there's a real test to run.

---

## 6. What's actually good — keep this

To be fair, since the ask was to be honest in both directions:

- **`UseCaseExecutor` mixin** (`execute_usecase.dart`) is a well-designed piece of infrastructure: automatic loading/error/success state, no `BuildContext` threading needed for toasts, clean `Either`-based folding. This is the kind of thing worth keeping and building the rest of the state pattern around.
- **`Either<AppException, T>` end-to-end** (datasource → repository → usecase → viewmodel) is a coherent, consistently-applied error-handling contract. Good discipline.
- **Theme-aware `BuildContext` extensions** (`theme_utils.dart`) — `context.primary`, `context.textPrimary`, `context.bodyMedium`, etc. — is a genuinely pleasant, low-friction API for consuming theme in widgets.
- **`BaseRemoteDatasource`**'s generic `get/post/put/patch/delete` + typed `parser` callback is a good abstraction that keeps datasource implementations (like `RemoteSigninDataSourceImpl`) down to a few lines each.
- **DI registration lifetimes are correct**: datasources/repositories/usecases as lazy singletons, ViewModels as factories (so each screen gets a fresh one, correctly scoped to its `ChangeNotifierProvider`). This is exactly right and easy to get wrong.
- **The `create_feature` / DI auto-wiring / route auto-wiring idea itself is the right ambition** — automatically wiring a new feature into routes and DI so a dev only writes business logic is genuinely valuable for velocity. The execution needs hardening (§3), but the concept is worth keeping and investing in, not abandoning.
- **The per-folder/per-feature export files** (added while fixing §2.1) give a clean, low-friction pattern going forward: every new core folder or feature just needs one `_exports.dart` alongside it, and `create_feature` now generates that automatically for new features.

---

## 7. Suggested priority order (remaining work)

1. **Harden the bricks (§3)** — the multi-day investment, but it's the piece that actually delivers on "flexible and scalable... easy to make pages and features."
2. **§4 / §5** — tackle incrementally as real features get built, using the first real non-signin feature as the forcing function to validate the fixes.

Happy to turn any remaining section into actual PRs — say the section/issue number and I'll implement and verify it the same way as everything fixed so far.
