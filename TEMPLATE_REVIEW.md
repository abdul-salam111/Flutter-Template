# Flutter Template — Senior Review & Improvement Plan

## 4. 🟡 Medium — architecture, state, and organization debt

### 4.4 No repository/datasource-level caching or offline strategy
`base_datasource.dart` and `base_repository.dart` are clean pass-throughs to the network with no caching layer, no offline-first consideration, and `internet_connection_checker` is a dependency that isn't actually wired into `DioHelper` or `BaseRepository` anywhere I found — it's in `pubspec.yaml` but unused. Either use it (e.g., check connectivity before firing requests and throw a friendlier `NoInternetException` proactively, rather than only reactively via `DioExceptionType.connectionError`) or drop the dependency.

### 4.5 `SessionController` (`lib/core/services/session_manager.dart`) mixes responsibilities and has a naming footgun
`getUserDetails` (line 7: `UserModel getUserDetails = UserModel();`) is a **field**, not a method — the name reads like a verb/getter but it's a mutable public field, mutated directly elsewhere in the same file. Access to the singleton is inconsistent across the codebase: `signin_viewmodel.dart` uses `SessionController.instance.saveUserInStorage(...)` while `splash_services.dart` uses `SessionController().getUserfromSharedpref()` / `SessionController().islogin` for the same underlying singleton — pick one access pattern (`.instance` or the bare factory constructor) and use it everywhere.

Also: `getUserfromSharedpref()` is a misleading name — nothing here uses `SharedPreferences`; storage goes through `flutter_secure_storage` (`core/local_storage/storage.dart`). Leftover naming from an earlier iteration of the template.

### 4.6 No `Either`-aware UI state contract for lists/pagination
`UseCaseExecutor` (in `execute_usecase.dart`) is a nice, well-built mixin — genuinely one of the better pieces of this codebase (automatic loading state + toast-on-error + no `BuildContext` needed). But it's designed for single-request/single-result flows only. There's no pattern yet for paginated lists (very common — nearly every real app has at least one list screen) — no `PagingController`-equivalent, no "loading more" state. Given how much of the rest of the template anticipates future features, it's worth adding this now, once, well, rather than every feature reinventing pagination state.

### 4.7 `route_names.dart` / `route_paths.dart` are hand-maintained parallel string constants
Every route needs an entry in both files kept in sync manually (or via `create_feature`, which now does this insertion at marker comments rather than brace-counting — see git history). This isn't wrong at 1 route, but as routes grow, consider whether `go_router`'s typed-route codegen (`go_router_builder`) is worth adopting now, before there are 20 hand-synced route pairs to migrate later.

### 4.8 No `.env`/secrets handling story, and `flutter_secure_storage` is the only "security" primitive present
There's no guidance for API keys, no `--dart-define` scaffolding, and no note about certificate pinning for production apps that need it. Not mandatory to build now, but worth at least a documented decision ("we use `--dart-define`, here's the pattern") so every project doesn't reinvent it.

---

## 5. 🟢 Low / polish

- **`analysis_options.yaml`** only pulls in `flutter_lints` defaults with nothing added — for a shared template, consider a stricter rule set (`prefer_const_constructors`, `always_use_package_imports` or consistently *not* — the codebase mixes relative imports (e.g. `../../../../core/theme/theme_exports.dart`) with would-be package imports; pick one and lint for it).
- **Mixed relative-import depths** (e.g. `../../../../core/...` in feature files) are fragile to move files around; consider switching to `package:flutter_template/...` absolute imports project-wide (and make sure the brick generators emit the same style).
- **`README.md`** is just a 10-step CLI cheat-sheet, no explanation of the architecture, folder conventions, how DI/routing/error-handling work, or how the bricks fit together. For a template meant to onboard other devs, this needs a real "Getting Started" + "Architecture" doc — this review can seed that.
- **`mason-lock.json`** has an absolute local path baked in — regenerated during the §3.5 rename (`mason get`) so it currently points at this machine's actual repo path, but that's incidental, not a fix: it's still an absolute path, so it'll go stale again the moment anyone else runs `mason get` on a different machine/drive letter. `mason-lock.json` should either not be committed, or bricks should be referenced by git/path relative to the repo, not an absolute local path.
- ~~**`CustomButton.fontsize`** is typed `int`...~~ **Resolved** — `CustomButton` now takes a nullable `double? fontSize` with no conversion. However the same anti-pattern still exists elsewhere: **`CustomTextFormField.labelFontSize`** (`core/widgets/custom_textfield.dart:23`, defaulted to `16`) is typed `int` and converted via `.toDouble()` at the two call sites that feed it into a `TextStyle(fontSize: ...)`. Same fix: make it `double?`.
- **`dio_helper.dart` imports `http_parser` without declaring it** — `flutter analyze` flags `depend_on_referenced_packages` at `core/networks/network_manager/dio_helper.dart:4`; `http_parser` is only present transitively, not as a direct `pubspec.yaml` dependency. Add it explicitly or stop depending on its API directly.
- **No CI at all** — no GitHub Actions running `flutter analyze` / `flutter test` on push. Several of the already-fixed blockers (the compile-ambiguity bug, the broken default test) would have been caught on day one by CI. Worth adding now that there's a real test to run. (The old §3.4's fix was manually re-syncing `flutter_architecture`'s hardcoded `provider`/`get_it`/`go_router` versions to match root `pubspec.yaml` — that's a one-time patch, not a fix for the drift itself; a CI check comparing the two would catch the next bump automatically.)
- **The hand-written `signin` feature itself still has a dead `SigninEntity`** (`lib/features/signin/domain/entities/signin_entity.dart`) — nothing constructs or references it (confirmed via grep, only the file's own declaration matches). This was found while fixing §3.3 (`create_feature` no longer generates unused entity files) — the *reference example* the brick was inconsistent with turns out to have the exact same dead-ceremony problem. Left unfixed here since it's outside a numbered brick issue, but worth a follow-up: either delete it or make `SigninRepository`/`SigninUsecase` actually return it.

---

## 6. What's actually good — keep this

To be fair, since the ask was to be honest in both directions:

- **`UseCaseExecutor` mixin** (`execute_usecase.dart`) is a well-designed piece of infrastructure: automatic loading/error/success state, no `BuildContext` threading needed for toasts, clean `Either`-based folding. This is the kind of thing worth keeping and building the rest of the state pattern around.
- **`Either<AppException, T>` end-to-end** (datasource → repository → usecase → viewmodel) is a coherent, consistently-applied error-handling contract. Good discipline.
- **Theme-aware `BuildContext` extensions** (`theme_utils.dart`) — `context.primary`, `context.textPrimary`, `context.bodyMedium`, etc. — is a genuinely pleasant, low-friction API for consuming theme in widgets.
- **`BaseRemoteDatasource`**'s generic `get/post/put/patch/delete` + typed `parser` callback is a good abstraction that keeps datasource implementations (like `RemoteSigninDataSourceImpl`) down to a few lines each.
- **DI registration lifetimes are correct**: datasources/repositories/usecases as lazy singletons, ViewModels as factories (so each screen gets a fresh one, correctly scoped to its `ChangeNotifierProvider`). This is exactly right and easy to get wrong.
- **The `create_feature` / DI auto-wiring / route auto-wiring idea itself is the right ambition** — automatically wiring a new feature into routes and DI so a dev only writes business logic is genuinely valuable for velocity, and it's since been hardened (marker-based insertion, freezed models, case-conversion fixes, real `__brick__` templating — see git history).
- **The per-folder/per-feature export files** (added while fixing §2.1) give a clean, low-friction pattern going forward: every new core folder or feature just needs one `_exports.dart` alongside it, and `create_feature` now generates that automatically for new features.

---

## 7. Suggested priority order (remaining work)

All originally-tracked brick issues (§3) are now fixed and verified — see git history. What's left is §4/§5 below: tackle incrementally as real features get built, using the first real non-signin feature as the forcing function to validate the fixes.

Happy to turn any remaining section into actual PRs — say the section/issue number and I'll implement and verify it the same way as everything fixed so far.
