# CLAUDE.md

Persistent context for AI agents working in this repo. Read this before exploring the
codebase from scratch — it saves re-deriving conventions that aren't obvious from the
code alone. This is the `clean_mvvm_riverpod` branch — sibling branches `clean_bloc`
(flutter_bloc + GetIt + fpdart `Either`), `clean_mvvm_provider` (Provider/ChangeNotifier
+ GetIt + a custom `Result<T>` type), and `clean_mvvm_getx` (GetX + GetX's own
`Bindings` DI + fpdart `Either`) exist using different stacks. Don't assume anything
from one applies to another without checking — this branch was built by porting
`clean_bloc` and swapping its state-management/DI layer for Riverpod; the rest
(networking, error handling, theme, utils, widgets, localization, secrets) is
unchanged from it.

> **Role:** Senior Flutter developer, architect, and team lead.

---

## 1. STACK

| Concern | Library |
|---|---|
| Architecture | Clean Architecture (Domain / Data / Presentation) |
| State management + DI | `flutter_riverpod` + `riverpod_annotation`/`riverpod_generator` (codegen, not the legacy manual API) |
| Navigation | go_router, itself a `@Riverpod(keepAlive: true)` provider (`appRouterProvider`) |
| HTTP | Dio via `DioHelper` + `BaseRemoteDatasource` |
| Models | Freezed + json_serializable |
| Error handling | fpdart `Either<Failure, T>` at the domain layer; `AsyncValue<T>` at the presentation layer |
| Storage | `flutter_secure_storage` via `LocalStorage` singleton |
| Toasts | `another_flushbar` via `AppToastsUtils` |
| Caching | `dio_cache_interceptor` (in-memory, 7-day stale) |
| Secrets | `envied` — `.env` → obfuscated `Env` class, see `SECRETS.txt` |
| Localization | `flutter_localizations` + ARB files, see §13a |
| Scaffold | Mason CLI bricks — `create_feature`/`add_screen`/`remove_screen`/`flutter_architecture` generate this branch's Riverpod-shaped code. See §19. |

---

## 2. COMMANDS

```bash
# Run
flutter run

# Lint
flutter analyze

# Tests
flutter test
flutter test test/unit/core/pagination_notifier_test.dart  # single file

# Code generation (Freezed models, riverpod_generator, envied)
dart run build_runner build --delete-conflicting-outputs
dart run build_runner watch --delete-conflicting-outputs

# If build_runner behaves oddly after adding/removing a .env value or a
# provider, clear its incremental cache first:
dart run build_runner clean

# Format & fix
dart format lib/ --line-length 100
dart fix --apply

# Mason scaffolding (see §19 — these generate this branch's Riverpod-shaped code)
mason make create_feature
mason make add_screen
mason make remove_screen
mason make flutter_architecture
mason make asset_generator      # stack-agnostic — safe to use as-is
mason make export_generator     # stack-agnostic — safe to use as-is
mason make add_constant         # stack-agnostic — safe to use as-is
```

Secrets setup (`.env`, first-time clone, CI): see **`SECRETS.txt`**, unchanged from
`clean_bloc`.

---

## 3. DIRECTORY STRUCTURE

```
lib/
├── main.dart                          # Entry: ProviderScope(child: MyApp())
├── core/
│   ├── constants/                     # API endpoints, app constants, enums, icons/images
│   │   ├── env.dart                   # @Envied secrets class — committed
│   │   └── env.g.dart                 # generated, gitignored (embeds local .env values)
│   ├── providers/                     # Riverpod equivalent of the old core/di/
│   │   ├── core_providers.dart        # LocalStorage, SessionController, SplashServices, ConnectivityService
│   │   ├── network_providers.dart     # Dio, DioHelper
│   │   └── connectivity_provider.dart # isOfflineProvider (Stream<bool>)
│   ├── local_storage/storage.dart     # LocalStorage singleton + StorageKeys
│   ├── networks/                      # unchanged from clean_bloc
│   │   ├── exceptions/app_exceptions.dart
│   │   ├── interceptors/auth_interceptor.dart
│   │   └── network_manager/dio_helper.dart
│   ├── services/
│   │   ├── session_manager.dart       # SessionController — plain Dart, provided via core_providers.dart
│   │   ├── session_entity.dart
│   │   ├── splash_services.dart
│   │   └── connectivity_service.dart
│   ├── shared/
│   │   ├── datasource/base_datasource.dart
│   │   ├── domain/
│   │   │   ├── failures/failure.dart
│   │   │   ├── repository/base_repository.dart
│   │   │   ├── usecases/usecase.dart
│   │   │   └── usecases/pagination_params.dart
│   │   ├── presentation/
│   │   │   ├── usecase/execute_usecase.dart      # AsyncNotifier equivalent of executeUsecase, see §7
│   │   │   └── pagination/                        # PaginationNotifier<T> + PaginationState<T>, see §7a
│   │   └── shared_exports.dart
│   ├── theme/
│   │   ├── theme.dart
│   │   ├── colors.dart
│   │   ├── theme_provider.dart        # ThemeModeNotifier — provider name is themeModeProvider, see §7c
│   │   └── theme_utils.dart
│   ├── utils/                         # unchanged from clean_bloc — see §13 inventory
│   └── widgets/                       # unchanged except api_status_builder.dart -> async_value_widget.dart
├── features/
│   └── <feature>/
│       ├── <feature>_exports.dart
│       ├── <feature>_providers.dart   # DataSource/Repository/Usecase providers — replaces register_<feature>.dart
│       ├── data/                      # unchanged shape from clean_bloc
│       ├── domain/                    # unchanged shape from clean_bloc — usecases still return Either<Failure, T>
│       └── presentation/<screen>/
│           ├── providers/             # <screen>_state.dart + <screen>_provider.dart — replaces blocs/
│           └── views/
├── l10n/                              # unchanged from clean_bloc, see §13a
└── routes/
    ├── route_names.dart
    ├── route_paths.dart
    └── routes.dart                    # appRouterProvider — GoRouter itself as a @Riverpod(keepAlive: true) provider
```

---

## 4. ARCHITECTURE RULES

**Layer dependency direction:** `Presentation → Domain ← Data`, `Core` shared by all.

1. **Domain** — pure Dart only. No Flutter, Dio, Riverpod, or provider imports. Usecases
   still `implements Usecase<SuccessType, Params>` and return `Future<Either<Failure, T>>`
   — this did not change from `clean_bloc`.
2. **Data** — implements Domain interfaces; uses Freezed models; extends `BaseRepository`
   for error mapping. Unchanged from `clean_bloc`.
3. **Presentation** — imports Domain only. Never imports Data. Uses `ConsumerWidget`/
   `ConsumerStatefulWidget`/`Consumer`, never `StatefulWidget` for anything that reads a
   provider (read via `ref`, not `context`).
4. **Core** — no feature-specific imports.

**No `get_it`, no `sl<T>()`, anywhere.** Riverpod's provider graph is the DI container.
Every dependency a class needs is either a constructor parameter supplied by a provider
function, or read via `ref.watch`/`ref.read` inside one.

---

## 5. ADDING A FEATURE

Domain and Data layers are unchanged from `clean_bloc` — an entity, an abstract
repository interface, a usecase implementing `Usecase<SuccessType, Params>`, a Freezed
model, a datasource extending `BaseRemoteDatasource`, a repository extending
`BaseRepository`. See `features/auth/` for a full worked example (all four layers).

### Providers (replaces GetIt registration)

```dart
// features/product/product_providers.dart
part 'product_providers.g.dart';

@Riverpod(keepAlive: true)
IProductRemoteDatasource productRemoteDatasource(Ref ref) =>
    ProductRemoteDatasourceImpl(dioHelper: ref.watch(dioHelperProvider));

@Riverpod(keepAlive: true)
IProductRepository productRepository(Ref ref) =>
    ProductRepositoryImpl(dataSource: ref.watch(productRemoteDatasourceProvider));

@Riverpod(keepAlive: true)
GetProductUsecase getProductUsecase(Ref ref) =>
    GetProductUsecase(repository: ref.watch(productRepositoryProvider));
```

`keepAlive: true` mirrors GetIt's `registerLazySingleton` — created once, reused for the
app's lifetime. Data/Repository/Usecase providers are always `keepAlive: true`; screen
controllers (below) are left `autoDispose` (the `@riverpod` default) — a fresh instance
per screen visit, mirroring the old `sl.registerFactory<XBloc>()`.

### Screen controller (replaces Bloc/Event/State)

```dart
// features/product/presentation/product/providers/product_state.dart
class ProductScreenState extends Equatable {
  final AsyncValue<ProductEntity>? product;
  const ProductScreenState({this.product});

  ProductScreenState copyWith({AsyncValue<ProductEntity>? product}) =>
      ProductScreenState(product: product ?? this.product);

  @override
  List<Object?> get props => [product];
}

// features/product/presentation/product/providers/product_provider.dart
part 'product_provider.g.dart';

@riverpod
class ProductController extends _$ProductController {
  @override
  ProductScreenState build() => const ProductScreenState();

  Future<void> fetch(String id) async {
    state = state.copyWith(product: const AsyncValue.loading());
    final usecase = ref.read(getProductUsecaseProvider);
    state = state.copyWith(product: await executeUsecase(() => usecase(id)));
  }
}
```

`executeUsecase` (`core/shared/presentation/usecase/execute_usecase.dart`) folds the
usecase's `Either<Failure, T>` into an `AsyncValue<T>` — the one piece of shared
boilerplate every controller uses instead of hand-rolling the fold. See §7.

If a screen's entire state *is* one async value with no extra form fields, skip the
wrapper class and make the controller's `build()`/state directly `AsyncValue<T>` (or
better, an `AsyncNotifier<T>` whose `build()` does the fetch) — `SplashController`
(`features/splash/presentation/providers/splash_provider.dart`) is that simpler shape;
`SigninController`/`SignupController` are the "form fields + one async submission field"
shape. Pick whichever fits the screen — don't force every screen into the same shape.

### View

```dart
class ProductView extends ConsumerWidget {
  const ProductView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final product = ref.watch(productControllerProvider.select((s) => s.product));

    ref.listen(productControllerProvider, (previous, next) {
      // one-shot side effects (toasts, dialogs, navigation) go here —
      // the ref.listen equivalent of a BlocConsumer/GetX ever() listener
    });

    return Scaffold(
      body: product == null
          ? const LoadingIndicator()
          : AsyncValueWidget<ProductEntity>(
              value: product,
              onRetry: () => ref.read(productControllerProvider.notifier).fetch('id'),
              builder: (context, product) => Text(product.name),
            ),
    );
  }
}
```

`.select(...)` is this branch's `buildWhen`/`BlocBuilder` equivalent — scope a widget's
rebuilds to one field instead of the whole state object. Wrap the narrowed part in its
own `Consumer` (see `signin_view.dart` for the pattern with per-field text inputs) so
only that subtree rebuilds on keystroke.

### Route

Unchanged mechanically from `clean_bloc` — add the `GoRoute` inside `appRouter`'s
`routes` list in `routes.dart` (it's a provider function body now, not a static field,
but the `GoRoute`/`RoutePaths`/`RouteNames` usage is identical).

---

## 6. NAMING QUIRK — riverpod_generator strips a trailing "Notifier"

A class named `FooNotifier` generates a provider named `fooProvider`, **not**
`fooNotifierProvider` — the generator strips the `Notifier` suffix. A class named
`FooController` generates `fooControllerProvider` (nothing stripped, since it doesn't
end in "Notifier"). This bit `theme_provider.dart` during this port: `ThemeModeNotifier`
produces `themeModeProvider`, not `themeModeNotifierProvider`. Check the generated
`.g.dart` file's `const xProvider = ...` line if a provider name doesn't resolve —
don't assume the class name maps predictably.

---

## 7. `executeUsecase` (AsyncNotifier helper)

```dart
Future<AsyncValue<T>> executeUsecase<T>(
  Future<Either<Failure, T>> Function() usecase,
) async {
  final result = await usecase();
  return result.fold(
    (failure) => AsyncValue<T>.error(failure, StackTrace.current),
    (data) => AsyncValue<T>.data(data),
  );
}
```

Call it from a controller method, assigning straight to `state`:

```dart
Future<void> submit() async {
  state = state.copyWith(submission: const AsyncValue.loading());
  state = state.copyWith(submission: await executeUsecase(() => _usecase(params)));
}
```

The `Failure` becomes the `AsyncValue`'s error — pattern-match on it in a view's
`ref.listen` (`error is Failure`) the same way the Bloc siblings match on `state.failure`,
and run it through `AppFailureMapper` to pick toast vs. dialog. See `signin_view.dart`'s
`ref.listen` block for the full worked example.

---

## 7a. Pagination (`PaginationNotifier` + `PaginatedListView`)

`PaginationNotifier<T>` is **not** `@riverpod`-annotated — it's generic over `T` and
closes over a `fetchPage` closure supplied per-screen, which doesn't fit codegen's
one-provider-per-annotated-class model. Build its provider with the
`paginationNotifierProvider<T>(...)` helper function instead, stored in a `late final`
field so the same provider instance is reused across rebuilds:

```dart
class _ProductListViewState extends ConsumerState<ProductListView> {
  late final productsPaginationProvider = paginationNotifierProvider<ProductEntity>(
    fetchPage: (page) => ref.read(getProductsUsecaseProvider)(
      PaginationParams(page: page, limit: 20),
    ),
  );

  @override
  Widget build(BuildContext context) {
    return PaginatedListView<ProductEntity>(
      provider: productsPaginationProvider,
      itemBuilder: (context, product) => ListTile(title: Text(product.name)),
    );
  }
}
```

`PaginatedListView` fetches the first page on mount, fetches the next page near the
bottom of the scroll, and handles loading/empty/error UI via `EmptyStateWidget`/
`ErrorStateWidget` — same contract as the Bloc sibling's version, just Riverpod-backed.

---

## 7b. Connectivity (offline banner)

`isOfflineProvider` (`core/providers/connectivity_provider.dart`) is a
`@Riverpod(keepAlive: true) Stream<bool>` wrapping `ConnectivityService`. `ConnectivityBanner`
(`core/widgets/connectivity_banner.dart`) watches it (`.value ?? false`) and wraps
`MaterialApp.router`'s `builder` in `main.dart` — every screen gets the "No internet
connection" banner automatically, no per-screen wiring. Don't add per-feature
connectivity checks; read `ref.watch(isOfflineProvider).value` if a screen needs to
react itself (e.g. disable a submit button).

---

## 7c. Theme

`themeModeProvider` (`core/theme/theme_provider.dart`, class `ThemeModeNotifier` — see
§6 for why the provider isn't called `themeModeNotifierProvider`) is an
`AsyncNotifier<bool>`. `build()` loads the persisted value on first watch — no separate
"load on startup" call needed, unlike the Bloc sibling's `..add(const LoadTheme())`.
`MyApp` reads `ref.watch(themeModeProvider).value ?? false` since the value is briefly
loading on cold start.

---

## 8. ROUTING (go_router)

`appRouterProvider` (`routes/routes.dart`) is `GoRouter` itself as a
`@Riverpod(keepAlive: true)` provider — built once, reused for the app's lifetime.
`MyApp` does `final router = ref.watch(appRouterProvider);` and passes it to
`MaterialApp.router(routerConfig: router)`.

The `redirect` guard reads `ref.read(sessionControllerProvider).isLoggedIn` — `ref.read`,
not `ref.watch`, deliberately: go_router already re-invokes `redirect` on every
navigation attempt, so it only needs the *current* value at that moment, not a reactive
rebuild trigger. This matches the Bloc sibling's originally non-reactive
`sl<SessionController>().isLoggedIn` read exactly.

```dart
context.push(RoutePaths.product);
context.go(RoutePaths.home);
context.pop();
context.goNamed(RouteNames.product);
```

Never use `Navigator.push()`.

---

## 9. NETWORK LAYER

Unchanged from `clean_bloc` — `DioHelper`, `BaseRemoteDatasource`, `AppException`
hierarchy, `AuthInterceptor` (only implements `onRequest`, no automatic 401 handling),
`pretty_dio_logger`, `dio_cache_interceptor`. The only difference: `Dio`/`DioHelper` are
now built inside `dioProvider`/`dioHelperProvider`
(`core/providers/network_providers.dart`) instead of `register_network.dart`, and
`AuthInterceptor` reads `ref.watch(sessionControllerProvider)` instead of `sl()`.

Base URL and the static app token come from `Env.baseUrl`/`Env.appToken`
(`lib/core/constants/api_endpoints.dart`), sourced from `.env` — see `SECRETS.txt`.

---

## 10. ERROR HANDLING CHAIN

```
DioException → AppException  (in DioHelper._handleDioError)
    → BaseRepository.execute() catches AppException → Left(Failure)
    → executeUsecase() folds Either into AsyncValue<T> (error case carries the Failure)
    → ref.listen in the view pattern-matches on `error is Failure`, maps via AppFailureMapper
    → toast / dialog per AppFailureMapper's ErrorDisplay
```

**Failure types** (`core/shared/domain/failures/failure.dart`) and **`AppFailureMapper`**
(`core/utils/failure_mapper.dart`) are byte-for-byte unchanged from `clean_bloc`.

---

## 11. THEME

See §7c. Context color/text-style extensions (`context.primary`, `context.bodyMedium`,
etc.) are unchanged from `clean_bloc` — `theme_utils.dart` doesn't touch state
management.

---

## 12. LOCAL STORAGE

Unchanged from `clean_bloc`:

```dart
final localStorage = ref.read(localStorageProvider);
await localStorage.setValues(StorageKeys.token, accessToken);
final token = await localStorage.readValues(StorageKeys.token);
```

---

## 13. UTILITIES

**Unchanged from `clean_bloc`** — same `heightBox`/`widthBox`, widget extensions
(`.center()`, `.expanded()`, `.withPadding()`, ...), `AppToastsUtils`, `Validator`,
date/currency/math/type-conversion utils. None of it touches state management. Check
`core/utils/utils_exports.dart` before writing a new helper — it's still the barrel to
import from.

---

## 13a. LOCALIZATION (intl / ARB)

Unchanged from `clean_bloc` — `lib/l10n/app_en.arb`/`app_es.arb`, `l10n.yaml`,
`generate: true` in `pubspec.yaml`, `context.l10n.signIn` via the `context.l10n`
extension. None of it is state-management-specific.

---

## 14. CORE WIDGETS REFERENCE

```dart
// Buttons — three variants
CustomButton(label: 'Submit', onPressed: fn, isLoading: bool, radius: 50, width: double.infinity)
CustomButton.outline(label: 'Cancel', onPressed: fn, outlineColor: color)
CustomButton.text(label: 'Skip', onPressed: fn, textColor: color)

// Inputs
CustomTextFormField(label: 'Email', hintText: '...', controller: ctrl, validator: Validator.email)
CustomTextFormField(  // async validation + server-side error — see custom_textfield.dart
  label: 'Username',
  asyncValidator: (value) => ref.read(checkUsernameUsecaseProvider)(value),
  errorText: state.usernameServerError,
)
SearchableDropdown(items: [...], controller: ctrl, onChanged: fn, label: 'Category')
CustomSearchField(onChanged: fn)

// App chrome
CustomAppBar(title: 'Screen')
AppLogo()

// Loading / state
LoadingIndicator()
LoadingPopup()
EmptyStateWidget(title: 'No results', subtitle: '...', icon: Iconsax.box, action: retryBtn)
ErrorStateWidget(message: '...', onRetry: fn)
AsyncValueWidget<T>(       // collapses loading/empty/error/data branching — see §7
  value: ref.watch(someProvider),
  onRetry: fn,
  builder: (context, data) => Text(data.toString()),
)

// Lists / connectivity — see §7a and §7b
PaginatedListView<T>(provider: someProvider, itemBuilder: (context, item) => ...)
ConnectivityBanner(child: ...)   // wraps MaterialApp.router's builder in main.dart
```

`CustomTextFormField` already has a built-in password-visibility toggle whenever
`obscureText: true` is passed. `AsyncValueWidget<T>` (`core/widgets/async_value_widget.dart`)
is the Riverpod equivalent of the Bloc sibling's `ApiStatusBuilder<T>` — don't hand-roll
`.when(loading:, error:, data:)` branching per screen when this covers it.

> **Note:** `ShimmerLoading`, `CardWrapper`, `PullToRefreshWrapper`, `LoadingOverlay`,
> `DividerWithText` are **not yet implemented**. Build them inline or add them to
> `core/widgets/` following the existing patterns.

---

## 15. UI STANDARDS

| Instead of | Use |
|---|---|
| `ElevatedButton` | `CustomButton` |
| `TextField` / `TextFormField` | `CustomTextFormField` |
| `AppBar` | `CustomAppBar` |
| `CircularProgressIndicator` | `LoadingIndicator()` |
| `SizedBox(height: x)` | `heightBox(x)` |
| `SizedBox(width: x)` | `widthBox(x)` |
| `Center(child: x)` | `x.center()` |
| `Padding(padding: p, child: x)` | `x.withPadding(p)` |
| `GestureDetector(onTap: fn, child: x)` | `x.onTap(fn)` |
| `Expanded(child: x)` | `x.expanded()` |
| `Theme.of(context).colorScheme.primary` | `context.primary` |
| `MediaQuery.of(context).size.width` | `context.screenWidth` |
| `StatefulWidget` + `setState` for provider-derived state | `ConsumerWidget`/`ConsumerStatefulWidget` + `ref.watch` |

Use `.select(...)` to scope rebuilds to one field — the Riverpod equivalent of
`BlocBuilder`'s `buildWhen`.

---

## 16. FILE NAMING

| Type | Convention | Example |
|---|---|---|
| Files | `snake_case.dart` | `product_provider.dart` |
| Classes | `PascalCase` | `ProductController` |
| Variables/methods | `camelCase` | `fetchProductById` |
| Barrel files | `<feature>_exports.dart` | `auth_exports.dart` |
| Screen state | `<Screen>ScreenState`/`<Screen>FormState` | `SignInFormState` |
| Screen controller | `<Screen>Controller` | `SigninController` |
| Provider file | `<screen>_provider.dart` | `signin_provider.dart` |

---

## 17. TESTING

```
test/
├── unit/
│   ├── features/<feature>/           # usecase/repository tests — mock repository/datasource
│   └── core/                          # e.g. pagination_notifier_test.dart
└── widget/
```

Test a controller with `ProviderContainer` + `overrideWith`/`overrideWithValue`, not a
widget pump, when you only need to verify state transitions:

```dart
final container = ProviderContainer(
  overrides: [someRepositoryProvider.overrideWithValue(fakeRepository)],
);
addTearDown(container.dispose);

final statuses = <SomeStatus>[];
container.listen(someControllerProvider, (prev, next) => statuses.add(next.status));

await container.read(someControllerProvider.notifier).doSomething();

expect(statuses, [SomeStatus.loading, SomeStatus.success]);
```

See `test/unit/core/pagination_notifier_test.dart` for a full worked example.

---

## 18. SELF-AUDIT CHECKLIST

**Architecture**
- [ ] No Data layer imports in Presentation
- [ ] Domain layer: zero Flutter/Dio/Riverpod imports
- [ ] All repository methods return `Future<Either<Failure, T>>`
- [ ] Datasources extend `BaseRemoteDatasource`; repositories extend `BaseRepository`
- [ ] No `get_it`/`sl<T>()` anywhere — every dependency flows through a provider
- [ ] Screen controllers are `autoDispose` (the `@riverpod` default); Data/Repository/Usecase
      providers are `@Riverpod(keepAlive: true)`

**UI**
- [ ] No raw `ElevatedButton`, `TextField`, `AppBar`, `CircularProgressIndicator` in feature views
- [ ] No `SizedBox(height/width: x)` — use `heightBox`/`widthBox`
- [ ] Colors from `context.*` or `AppColors.*`, never `Colors.*`
- [ ] Text styles from `context.bodyMedium` etc., never hardcoded sizes
- [ ] `.select(...)` used to scope rebuilds where possible
- [ ] Loading/empty/error states go through `AsyncValueWidget`/`EmptyStateWidget`/`ErrorStateWidget`

**Code quality**
- [ ] No `print()` — use `appLogger.d/e/w`
- [ ] No `Navigator.push()` — use `context.go()` / `context.push()`
- [ ] No business logic inside view widgets
- [ ] No commented-out code committed
- [ ] No secrets/API keys/tokens as literals — add them via `.env` + `Env`, see `SECRETS.txt`

---

## 19. MASON BRICKS — ported to this branch's stack

`bricks/create_feature`, `bricks/add_screen`, `bricks/remove_screen`, and
`bricks/flutter_architecture` were ported from Bloc+GetIt-shaped generator output to this
branch's Riverpod stack (screen `providers/` instead of `blocs/`, `<feature>_providers.dart`
with `@Riverpod(keepAlive: true)` functions instead of `register_<feature>.dart` +
`sl.registerLazySingleton`/`registerFactory` — a screen controller needs no separate
registration step at all, since `@riverpod` codegen creates its provider automatically).
`bricks/asset_generator`, `bricks/export_generator`, and `bricks/add_constant` were already
stack-agnostic and needed no changes.

`add_screen` asks for a screen shape instead of a state-management library: `form` (fields +
one async `submission` — the `SignInFormState` shape) or `async` (the entire state is one
async value fetched in `build()` — the `SplashController` shape). See §5 for which to pick.

All four hooks were verified end to end (`mason make` → `dart run build_runner build` →
`flutter analyze`, zero errors) across: a fresh feature, a screen added to an existing
feature in both shapes, a screen added to a brand-new presentation-only feature, screen
removal, and the full `flutter_architecture` project scaffold including its dependency
installer. `remove_feature` does not exist as a brick yet — deleting a whole feature module
is still a manual `rm -rf lib/features/<feature>` plus removing its route/barrel
references by hand.

---

*Branched from `clean_bloc` on 2026-08-28 — ported state management/DI from
flutter_bloc + GetIt to flutter_riverpod (codegen), including the Mason bricks (§19).*
