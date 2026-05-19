# CLAUDE.md — Flutter Template (Clean Architecture + BLoC)

> **Role Context:** You are acting as a senior Flutter developer, architect, and team lead.  
> This file is the authoritative guide for working in this repository. Read it in full before making any changes.

---

## 1. PROJECT IDENTITY

| Field | Value |
|-------|-------|
| **Name** | Flutter Template |
| **Purpose** | Production-ready starting point for Flutter apps |
| **Architecture** | Clean Architecture (Domain / Data / Presentation) |
| **State Management** | BLoC + Cubit (flutter_bloc ^8.1.3) |
| **DI** | GetIt (^9.0.5) |
| **Navigation** | GoRouter (^17.0.0) |
| **HTTP** | Dio (^5.9.0) |
| **Models** | Freezed + json_serializable |
| **Functional** | fpdart (Either<Failure, Success>) |
| **Storage** | flutter_secure_storage |
| **Code Gen** | Mason CLI bricks |

**This template is meant to be cloned and extended — never modify core/ unless improving the shared infrastructure.**

---

## 2. DIRECTORY STRUCTURE (CANONICAL)

```
lib/
├── main.dart                     # App entry point; sets up DI, ThemeBloc, GoRouter
├── core/                         # Shared infrastructure — do NOT add feature logic here
│   ├── constants/                # API endpoints, app constants, enums, icons, images
│   ├── di/                       # GetIt service locator setup
│   ├── local_storage/            # flutter_secure_storage wrapper
│   ├── networks/                 # Dio network manager + exception hierarchy
│   ├── services/                 # SessionManager, SplashServices
│   ├── shared/                   # Abstract base classes (DataSource, Repository, Usecase, Failure)
│   ├── theme/                    # Colors, ThemeData, ThemeBloc
│   ├── utils/                    # Extensions, validators, formatters, toast, date, type-conversion
│   └── widgets/                  # Reusable UI components + widget extensions
├── features/                     # One folder per feature (auth, splash, home, etc.)
│   └── <feature_name>/
│       ├── <feature>_exports.dart
│       ├── data/
│       │   ├── datasources/      # Remote/Local datasource implementations
│       │   ├── models/
│       │   │   ├── request_models/   # Freezed request DTOs
│       │   │   └── response_models/  # Freezed response DTOs
│       │   └── repositories_impl/
│       ├── domain/
│       │   ├── entities/         # Pure Dart domain entities
│       │   ├── repositories/     # Abstract repository interfaces
│       │   └── usecases/         # One class per use case
│       └── presentation/
│           └── <screen_name>/
│               ├── blocs/        # BLoC: event, state, bloc files
│               └── views/        # Screen widget(s)
└── routes/                       # GoRouter definitions, route names, route paths
```

---

## 3. ARCHITECTURAL RULES (ENFORCE STRICTLY)

### Layer dependency direction
```
Presentation → Domain ← Data
         Core (shared by all layers)
```

1. **Domain layer** — pure Dart only. No Flutter, no Dio, no GetIt imports.
2. **Data layer** — imports Domain interfaces; implements them. Uses Freezed models.
3. **Presentation layer** — imports Domain entities and usecases only. Never imports Data layer directly.
4. **Core layer** — no feature-specific imports. Shared infrastructure only.

### Either / fpdart
- All repository methods return `Future<Either<Failure, T>>`.
- Use `BaseRepository.execute()` to wrap datasource calls automatically.
- Usecases call the repository and return `Either<Failure, T>`.
- BLoC calls usecases via `UsecaseExecuterMixin.executeUsecase()`.

---

## 4. ADDING A NEW FEATURE (STEP-BY-STEP)

### Option A — Mason (preferred)
```bash
mason make create_page
# Follow the prompts: feature name, screen name, with BLoC or Cubit
```

### Option B — Manual steps

**Step 1: Domain layer**
```dart
// entities/<name>_entity.dart
class ProductEntity {
  final String id;
  final String name;
  const ProductEntity({required this.id, required this.name});
}

// repositories/<name>_repository.dart
abstract class ProductRepository {
  Future<Either<Failure, ProductEntity>> getProduct(String id);
}

// usecases/get_product_usecase.dart
class GetProductUsecase implements Usecase<ProductEntity, String> {
  final ProductRepository _repo;
  GetProductUsecase(this._repo);

  @override
  Future<Either<Failure, ProductEntity>> call(String params) =>
      _repo.getProduct(params);
}
```

**Step 2: Data layer — model (Freezed)**
```dart
// models/response_models/product/product.dart
@freezed
class Product with _$Product {
  const factory Product({
    required String id,
    @JsonKey(name: 'product_name') required String name,
  }) = _Product;

  factory Product.fromJson(Map<String, dynamic> json) => _$ProductFromJson(json);
}
```
Run code generation:
```bash
dart run build_runner build --delete-conflicting-outputs
```

**Step 3: Data layer — datasource**
```dart
// datasources/product_remote_datasource/product_remote_datasource.dart
abstract class IProductRemoteDatasource {
  Future<Product> getProduct(String id);
}

class ProductRemoteDatasourceImpl extends BaseRemoteDatasource
    implements IProductRemoteDatasource {
  @override
  Future<Product> getProduct(String id) =>
      get(ApiEndPoints.product(id), fromJson: Product.fromJson);
}
```

**Step 4: Data layer — repository implementation**
```dart
// repositories_impl/product_repository_impl.dart
class ProductRepositoryImpl extends BaseRepository
    implements ProductRepository {
  final IProductRemoteDatasource _ds;
  ProductRepositoryImpl(this._ds);

  @override
  Future<Either<Failure, ProductEntity>> getProduct(String id) =>
      execute(() async {
        final model = await _ds.getProduct(id);
        return ProductEntity(id: model.id, name: model.name);
      });
}
```

**Step 5: Presentation — BLoC**
```dart
// blocs/product_bloc.dart
class ProductBloc extends Bloc<ProductEvent, ProductState>
    with UsecaseExecuterMixin {
  final GetProductUsecase _usecase;
  ProductBloc(this._usecase) : super(const ProductState()) {
    on<FetchProductEvent>(_onFetch);
  }

  Future<void> _onFetch(FetchProductEvent event, Emitter<ProductState> emit) =>
      executeUsecase(
        usecase: () => _usecase(event.id),
        emit: emit,
        onSuccess: (entity) => state.copyWith(product: entity, status: ApiStatus.success),
        onFailure: (failure) => state.copyWith(status: ApiStatus.failure, message: failure.toString()),
        loadingState: state.copyWith(status: ApiStatus.loading),
      );
}
```

**Step 6: DI registration**
```dart
// core/di/register_<feature>.dart
void registerProduct() {
  sl.registerLazySingleton<IProductRemoteDatasource>(
      () => ProductRemoteDatasourceImpl(sl()));
  sl.registerLazySingleton<ProductRepository>(
      () => ProductRepositoryImpl(sl()));
  sl.registerLazySingleton(() => GetProductUsecase(sl()));
}
```
Then call `registerProduct()` inside `setupLocator()` in `app_dependencies.dart`.

**Step 7: Routes**
```dart
// routes/route_paths.dart — add: static const product = '/product/:id';
// routes/route_names.dart — add: static const product = 'product';
// routes/routes.dart — add GoRoute inside appRoutes
GoRoute(
  path: RoutePaths.product,
  name: RouteNames.product,
  builder: (ctx, state) => BlocProvider(
    create: (_) => sl<ProductBloc>(),
    child: ProductView(id: state.pathParameters['id']!),
  ),
),
```

**Step 8: Barrel exports**
```dart
// features/product/product_exports.dart
export 'data/datasources/...';
export 'data/models/...';
export 'data/repositories_impl/...';
export 'domain/entities/...';
export 'domain/repositories/...';
export 'domain/usecases/...';
export 'presentation/...';
```

---

## 5. DI CONVENTIONS

- **All registrations use `registerLazySingleton`** unless scoped lifetime is needed.
- Register in this order: DataSource → Repository → Usecase → BLoC (BLoCs are usually `registerFactory`).
- BLoCs are **always** `registerFactory` (new instance per screen):
  ```dart
  sl.registerFactory(() => ProductBloc(sl()));
  ```
- Provide BLoC via `BlocProvider(create: (_) => sl<ProductBloc>())` at the route level, NOT inside the widget tree.

---

## 6. BLoC PATTERNS

### State template
States use **Equatable** (not Freezed) — manual `copyWith` keeps things explicit and avoids code generation overhead for presentation layer classes.

```dart
class ProductState extends Equatable {
  final ProductEntity? product;
  final ApiStatus status;
  final String message;

  const ProductState({
    this.product,
    this.status = ApiStatus.initial,
    this.message = '',
  });

  ProductState copyWith({
    ProductEntity? product,
    ApiStatus? status,
    String? message,
  }) {
    return ProductState(
      product: product ?? this.product,
      status: status ?? this.status,
      message: message ?? this.message,
    );
  }

  @override
  List<Object?> get props => [product, status, message];
}
```

### Event template
```dart
abstract class ProductEvent extends Equatable {
  const ProductEvent();
  @override
  List<Object?> get props => [];
}

class FetchProductEvent extends ProductEvent {
  final String id;
  const FetchProductEvent(this.id);
  @override
  List<Object?> get props => [id];
}
```

### BlocBuilder optimization
```dart
BlocBuilder<ProductBloc, ProductState>(
  buildWhen: (prev, curr) => prev.product != curr.product,
  builder: (ctx, state) => ...,
)
```

### BlocConsumer for side effects
```dart
BlocConsumer<ProductBloc, ProductState>(
  listenWhen: (prev, curr) => curr.status != prev.status,
  listener: (ctx, state) {
    if (state.status == ApiStatus.success) context.showSuccessToast('Done!');
    if (state.status == ApiStatus.failure) context.showErrorToast(state.message);
  },
  builder: (ctx, state) => ...,
)
```

---

## 7. ERROR HANDLING CHAIN

```
DioException → AppException (in DioHelper)
    → Failure (in BaseRepository.execute())
    → Either.left(Failure) (returned to usecase → BLoC)
    → ApiStatus.failure + message (in BLoC state)
    → Toast / inline error (in view listener)
```

**Failure subtypes** (in `core/shared/domain/failures/failure.dart`):
- `AuthFailure` → show login screen
- `NetworkFailure` → "No internet connection"
- `ServerFailure` → "Server error, try again"
- `ValidationFailure` → inline field error
- `NotFoundFailure` → "Not found"
- `CacheFailure` → "Local data error"
- `UnknownFailure` → "Something went wrong"

Use `AppFailureMapper.map(failure)` to convert to `UserFacingError` (toast / inline / fullScreen / dialog).

---

## 8. NETWORK LAYER

```dart
// In DioHelper — all methods available via BaseRemoteDatasource:
post<T>(endpoint, data: body, fromJson: T.fromJson)
postList<T>(endpoint, data: body, fromJson: T.fromJson)
get<T>(endpoint, fromJson: T.fromJson)
getList<T>(endpoint, fromJson: T.fromJson)
put<T>(endpoint, data: body, fromJson: T.fromJson)
patch<T>(endpoint, data: body, fromJson: T.fromJson)
delete<T>(endpoint, fromJson: T.fromJson)

// File upload:
uploadFile(endpoint, filePath: path, additionalFields: {...})
uploadMultipleFiles(endpoint, filePaths: [...])
```

Set base URL in `core/constants/api_endpoints.dart`:
```dart
static const String baseUrl = 'https://api.yourapp.com/v1';
```

---

## 9. THEME & STYLING

**Accessing theme in widgets:**
```dart
context.primary         // Primary color
context.error           // Error color
context.surface         // Surface color
context.textPrimary     // Primary text color
context.isDark          // bool
context.bodyMedium      // TextStyle
context.displayLarge    // TextStyle
context.border          // Border color
```

**Widget extensions (chain on any widget):**
```dart
Text('Hello')
  .withPadding(all: 16)
  .withBackground(Colors.white)
  .withRoundedCorners(8)
  .withShadow()
  .onTap(() => print('tapped'))
```

**Colors:** All defined in `AppColors` — use semantic names (`AppColors.success`, `AppColors.warning`) over raw hex.

**Typography:** Google Fonts Roboto. Use theme text styles, never hardcode font sizes.

---

## 10. AVAILABLE UTILITIES

### Validators
```dart
Validator.email(value)          // Email validation
Validator.password(value)       // Strong password check
Validator.phone(value)          // Phone validation
Validator.required(value)       // Not empty
Validator.minLength(value, 6)   // Min length
```

### Extensions on String
```dart
'hello'.capitalize          // 'Hello'
'test@email.com'.isEmail    // true
'+923001234567'.isPhone     // true
```

### Extensions on DateTime
```dart
DateTime.now().timeAgo       // '2 hours ago'
date.formatDate              // '14 May 2026'
date.isToday                 // true
date.nextBusinessDay         // DateTime
```

### Type conversion (null-safe)
```dart
dynamic val = '42';
val.safeToInt      // 42
val.safeToDouble   // 42.0
val.safeToBool     // null (not bool-like)
```

### Toasts
```dart
context.showSuccessToast('Saved!')
context.showErrorToast('Failed!')
context.showWarningToast('Check input')
context.showLoaderDialog()
context.hideLoaderDialog()
```

### Reusable widgets
```dart
CustomButton(text: 'Submit', onPressed: fn, isLoading: state.apiStatus == ApiStatus.LOADING)
CustomTextFormField(label: 'Email', controller: ctrl, validator: Validator.email)
CustomSearchField(onChanged: fn)
CustomAppBar(title: 'Screen')
LoadingIndicator()
EmptyStateWidget(title: 'No data', icon: Icons.inbox)
ErrorStateWidget(message: 'Error', onRetry: fn)
ShimmerLoading(isLoading: true, child: placeholder)
CardWrapper(child: content, onTap: fn)
DividerWithText(text: 'or')
LoadingOverlay(isLoading: state.apiStatus == ApiStatus.LOADING, child: body)
PullToRefreshWrapper(onRefresh: fn, child: list)
AnimatedVisibility(visible: condition, child: widget)
```

---

## 11. CODE GENERATION

```bash
# Generate Freezed models + JSON
dart run build_runner build --delete-conflicting-outputs

# Watch mode during development
dart run build_runner watch --delete-conflicting-outputs

# Mason — create full feature scaffold
mason make create_page

# Mason — create project structure from scratch
mason make flutter_architecture

# Mason — generate asset constants
mason make asset_generator

# Mason — generate barrel exports
mason make export_generator
```

---

## 12. FILE NAMING CONVENTIONS

| Type | Convention | Example |
|------|-----------|---------|
| Files | `snake_case.dart` | `product_repository.dart` |
| Classes | `PascalCase` | `ProductRepository` |
| Variables/methods | `camelCase` | `getProductById` |
| Constants | `camelCase` | `baseUrl` |
| Enums | `PascalCase` + values `camelCase` | `ApiStatus.loading` |
| Private members | `_camelCase` | `_repository` |
| Barrel files | `<feature>_exports.dart` | `auth_exports.dart` |

---

## 13. COMMON ANTI-PATTERNS TO AVOID

| Anti-pattern | Correct approach |
|---|---|
| Importing Data layer from Presentation | Import Domain only |
| `context.findAncestorWidgetOfExactType` for BLoC | Use `context.read<Bloc>()` |
| `setState` inside BLoC screens | Use BlocBuilder/BlocConsumer |
| Hardcoded colors (`Colors.red`) | Use `AppColors.*` or `context.primary` |
| Hardcoded font sizes | Use `context.bodyMedium.copyWith(...)` |
| `print()` statements | Use `Prints.log()` or remove for release |
| Business logic in Views | Move to BLoC event handlers |
| Direct Dio calls in BLoC | Always go through Repository → Usecase |
| Registering BLoC as lazy singleton | Use `registerFactory` for BLoCs |
| Catching generic `Exception` | Use `AppException` subtypes |
| `Navigator.push()` for navigation | Use `context.goNamed(RouteNames.x)` |

---

## 14. TESTING CONVENTIONS (TO IMPLEMENT)

```
test/
├── unit/
│   ├── core/
│   └── features/<feature>/
│       ├── domain/         # Usecase tests (mock repository)
│       ├── data/           # Repository impl tests (mock datasource)
│       └── presentation/   # BLoC tests (mock usecase)
├── widget/
│   └── features/<feature>/ # Widget tests with BlocProvider
└── integration/
    └── app_test.dart
```

**Mock pattern:**
```dart
@GenerateMocks([ProductRepository])
void main() {
  late MockProductRepository mockRepo;
  late GetProductUsecase usecase;

  setUp(() {
    mockRepo = MockProductRepository();
    usecase = GetProductUsecase(mockRepo);
  });

  test('should return ProductEntity when repository succeeds', () async {
    when(mockRepo.getProduct('1'))
        .thenAnswer((_) async => Right(ProductEntity(id: '1', name: 'Test')));

    final result = await usecase('1');
    expect(result, isA<Right<Failure, ProductEntity>>());
  });
}
```

---

## 15. ENVIRONMENT CONFIGURATION

Set your API base URL before starting a project:
```dart
// lib/core/constants/api_endpoints.dart
static const String baseUrl = 'https://api.yourapp.com/v1';
```

For multi-environment support (dev/staging/prod), use `--dart-define`:
```bash
flutter run --dart-define=ENV=staging --dart-define=BASE_URL=https://staging.api.com
```

Then read in Dart:
```dart
const env = String.fromEnvironment('ENV', defaultValue: 'dev');
const baseUrl = String.fromEnvironment('BASE_URL', defaultValue: 'https://localhost');
```

---

## 16. KEY DEPENDENCY VERSIONS

```yaml
flutter_bloc: ^8.1.3
bloc: ^8.1.2
go_router: ^17.0.0
dio: ^5.9.0
get_it: ^9.0.5
freezed_annotation: ^3.1.0
json_annotation: ^4.9.0
fpdart: ^1.2.0
flutter_secure_storage: ^9.2.4
google_fonts: ^6.3.2
equatable: ^2.0.5
cached_network_image: ^3.4.1
# Dev
freezed: ^3.2.3
json_serializable: ^6.9.4
build_runner: ^2.8.0
mason: ^0.1.1
```

---

## 17. RECOMMENDED IMPROVEMENTS (ROADMAP)

When extending this template for a real project, add in this order:

1. **Flavors** — `dev`, `staging`, `prod` build configurations
2. **Localization** — `flutter_localizations` + `intl` ARB files (package already imported)
3. **Unit tests** — BLoC tests, usecase tests with Mockito/Mocktail
4. **CI/CD** — GitHub Actions: lint, test, build APK/IPA
5. **Crashlytics** — Firebase crash reporting in release builds
6. **Analytics** — Firebase Analytics event tracking
7. **Push notifications** — FCM setup
8. **Deep linking** — GoRouter redirect handling
9. **Offline support** — Hive/Isar local cache layer
10. **Accessibility** — Semantics labels on custom widgets
11. **Performance** — `DevTools` profiling baseline before shipping

---

## 18. QUICK REFERENCE COMMANDS

```bash
# Run app
flutter run

# Run on specific device
flutter run -d <device_id>

# Build APK (release)
flutter build apk --release

# Build iOS (release)
flutter build ios --release

# Run all tests
flutter test

# Analyze code
flutter analyze

# Format code
dart format lib/ --line-length 100

# Code generation (models)
dart run build_runner build --delete-conflicting-outputs

# Mason scaffold
mason make create_page
mason make flutter_architecture
```

---

## 19. UI CODING STANDARDS (ENFORCE ON EVERY VIEW)

These rules apply any time you write or review UI code. They are not suggestions — treat violations as bugs.

### 19.1 Always use Dart shorthands and helpers over raw Flutter constructs

| Instead of | Write |
|---|---|
| `SizedBox(height: 16)` | `heightBox(16)` |
| `SizedBox(width: 8)` | `widthBox(8)` |
| `Center(child: x)` | `x.center()` |
| `Padding(padding: EdgeInsets.all(16), child: x)` | `x.withPadding(EdgeInsets.all(16))` |
| `Expanded(child: x)` | `x.expanded()` |
| `Flexible(child: x)` | `x.flexible()` |
| `Opacity(opacity: 0.5, child: x)` | `x.withOpacity(0.5)` |
| `Align(alignment: Alignment.centerLeft, child: x)` | `x.align(Alignment.centerLeft)` |
| `GestureDetector(onTap: fn, child: x)` | `x.onTap(fn)` |
| `ClipRRect(borderRadius: ..., child: x)` | `x.withRoundedCorners(12)` |
| `Visibility(visible: cond, child: x)` | `x.visible(cond)` or `x.showIf(cond)` |
| `SingleChildScrollView(child: x)` | `x.scrollable()` |
| `Theme.of(context).colorScheme.primary` | `context.primary` |
| `Theme.of(context).textTheme.bodyMedium` | `context.bodyMedium` |
| `MediaQuery.of(context).size.width` | `context.screenWidth` |
| `Theme.of(context).brightness == Brightness.dark` | `context.isDark` |

### 19.2 Always use custom widgets — never raw Material widgets for standard UI

| Instead of | Write |
|---|---|
| `ElevatedButton(...)` | `CustomButton(text: ..., onPressed: ..., isLoading: ...)` |
| `TextField(...)` / `TextFormField(...)` | `CustomTextFormField(label: ..., controller: ..., validator: ...)` |
| `AppBar(...)` | `CustomAppBar(title: ...)` |
| `CircularProgressIndicator()` | `LoadingIndicator()` |
| Inline empty state column | `EmptyStateWidget(title: ..., icon: ..., subtitle: ...)` |
| Inline error column with retry | `ErrorStateWidget(message: ..., onRetry: ...)` |
| Raw shimmer animation | `ShimmerLoading(isLoading: ..., child: ...)` |
| `Card(child: Padding(...))` | `CardWrapper(child: ..., onTap: ...)` |
| `Stack` loading overlay | `LoadingOverlay(isLoading: ..., child: ...)` |
| `RefreshIndicator(...)` | `PullToRefreshWrapper(onRefresh: ..., child: ...)` |
| Divider + Row + text | `DividerWithText(text: 'or')` |

### 19.3 BLoC status pattern — always switch on ApiStatus in views

```dart
// ✅ Correct: switch on ApiStatus in builder
BlocBuilder<ProductBloc, ProductState>(
  builder: (context, state) => switch (state.apiStatus) {
    ApiStatus.LOADING => const ShimmerLoading(isLoading: true, child: _Placeholder()),
    ApiStatus.FAILURE => ErrorStateWidget(message: state.message, onRetry: () => context.read<ProductBloc>().add(const FetchProducts())),
    ApiStatus.SUCCESS => _ProductList(items: state.items),
    _ => const SizedBox.shrink(),
  },
)

// ✅ Correct: listener handles toasts/navigation
BlocConsumer<ProductBloc, ProductState>(
  listenWhen: (p, c) => p.apiStatus != c.apiStatus,
  listener: (context, state) {
    if (state.apiStatus == ApiStatus.SUCCESS) AppToastsUtils.showSuccessTop(context, 'Done!');
    if (state.apiStatus == ApiStatus.FAILURE) AppToastsUtils.showErrorTop(context, state.message ?? '');
  },
  builder: (context, state) => ...,
)
```

### 19.4 Prefer `const` constructors everywhere possible

```dart
// ✅
const Text('Hello')
const SizedBox(height: 16)
const EdgeInsets.all(16)
const Icon(Icons.check)

// ❌ — pointless allocation
Text('Hello')
SizedBox(height: 16)
```

### 19.5 Chain widget extensions in readable order

```dart
// ✅ Clear, readable pipeline
Text(user.name)
  .withPadding(const EdgeInsets.symmetric(horizontal: 12))
  .withBackground(context.surface, borderRadius: BorderRadius.circular(8))
  .onTap(() => context.goNamed(RouteNames.profile))

// ❌ Deeply nested constructors
GestureDetector(
  onTap: () => context.goNamed(RouteNames.profile),
  child: Container(
    padding: const EdgeInsets.symmetric(horizontal: 12),
    decoration: BoxDecoration(color: context.surface, borderRadius: BorderRadius.circular(8)),
    child: Text(user.name),
  ),
)
```

---

## 20. SUGGESTED ADDITIONS — WIDGETS, UTILS & BRICKS

These are not yet in the template. Add them as the project grows. Each has a clear use case and will save repeated boilerplate.

### 20.1 Widgets to add to `core/widgets/`

| Widget | Purpose | Usage |
|---|---|---|
| `AppNetworkImage` | `CachedNetworkImage` with shimmer placeholder + error fallback | Profile photos, product images, thumbnails |
| `SectionHeader` | Row with bold label + optional trailing `TextButton` | List section titles with "See all" |
| `StatusChip` | Colored rounded chip for statuses | Order status, user role, availability badge |
| `QuantitySelector` | `−` / value / `+` row with min/max guard | Cart items, booking seats |
| `AppBottomSheet` | `showModalBottomSheet` wrapper with handle bar + padding | Filters, action menus, detail panels |
| `AppDialog` | `showDialog` wrapper with title/body/actions | Confirm delete, logout prompt |
| `AppListTile` | Themed `ListTile` with leading icon, subtitle, trailing | Settings, menu items, contact rows |
| `PinCodeField` | 4/6-digit OTP input row | SMS verification screens |
| `ExpandableSection` | Collapsible content with animated arrow | FAQ, filter groups, address details |
| `RatingBar` | Tap-to-rate star row | Product/service reviews |

**Priority first: `AppNetworkImage`, `SectionHeader`, `StatusChip`, `AppDialog`** — these appear on almost every real screen.

#### Template: `AppNetworkImage`
```dart
AppNetworkImage(
  url: user.avatarUrl,
  width: 48,
  height: 48,
  borderRadius: 24,    // circular
  fit: BoxFit.cover,
)
```

#### Template: `SectionHeader`
```dart
SectionHeader(
  title: 'Recent Orders',
  actionLabel: 'See all',
  onAction: () => context.goNamed(RouteNames.orders),
)
```

#### Template: `StatusChip`
```dart
StatusChip(label: order.status, type: StatusType.success)  // green
StatusChip(label: 'Pending', type: StatusType.warning)      // amber
StatusChip(label: 'Cancelled', type: StatusType.error)      // red
```

#### Template: `AppDialog`
```dart
AppDialog.confirm(
  context,
  title: 'Delete account?',
  message: 'This cannot be undone.',
  onConfirm: () => context.read<ProfileBloc>().add(const DeleteAccount()),
);
```

### 20.2 Utils to add to `core/utils/`

| Util | Methods | Use case |
|---|---|---|
| `ClipboardUtils` | `copy(context, text)` | Copy order ID, promo code — shows toast automatically |
| `LaunchUtils` | `url(uri)`, `phone(number)`, `email(address)` | Open browser, dialer, mail app |
| `PermissionUtils` | `requestCamera()`, `requestLocation()`, `requestNotification()` | Feature-gated permission requests |
| `ImagePickerUtils` | `fromGallery()`, `fromCamera()` → `File?` | Profile photo, attachment upload |
| `BiometricUtils` | `isAvailable()`, `authenticate()` → `bool` | Fingerprint/Face ID gate |

#### Template: `ClipboardUtils`
```dart
// In a view
ClipboardUtils.copy(context, order.id);  // copies + shows "Copied!" toast
```

#### Template: `LaunchUtils`
```dart
LaunchUtils.url('https://support.yourapp.com');
LaunchUtils.phone('+923001234567');
LaunchUtils.email('support@yourapp.com');
```

### 20.3 Mason bricks to add

| Brick | Command | What it generates |
|---|---|---|
| `add_model` | `mason make add_model` | Freezed request + response model pair with `fromJson`/`toJson` in the right feature folder |
| `add_usecase` | `mason make add_usecase` | Usecase class, wires into DI, adds method stub to repository interface + impl |
| `add_cubit_screen` | `mason make add_cubit_screen` | Full cubit + state + view for simple local-state screens (no API call needed) |
| `generate_tests` | `mason make generate_tests` | BLoC test file scaffold with mock repo, happy-path + failure test stubs |

**Priority: `add_model` and `add_usecase`** — they eliminate the most repetitive boilerplate after `create_feature` and `add_screen`.

---

## 21. SELF-AUDIT CHECKLIST (run before marking any PR ready)

Use this checklist to audit any view or feature added to the project.

**Architecture**
- [ ] No Data layer imports in Presentation layer
- [ ] Domain layer has zero Flutter/Dio/GetIt imports
- [ ] All repository methods return `Future<Either<Failure, T>>`
- [ ] BLoC registered as `registerFactory`, not `registerLazySingleton`
- [ ] BLoC provided at route level, not inside the widget tree

**UI**
- [ ] No raw `ElevatedButton`, `TextField`, `AppBar`, `CircularProgressIndicator` in feature views
- [ ] No `SizedBox(height: x)` — use `heightBox(x)`; no `SizedBox(width: x)` — use `widthBox(x)`
- [ ] No `Center(child: x)` — use `x.center()`
- [ ] Colors come from `context.*` or `AppColors.*`, never raw `Colors.*`
- [ ] Text styles come from `context.bodyMedium` etc., never hardcoded font sizes
- [ ] Every `const`-eligible widget has the `const` keyword
- [ ] `ApiStatus.LOADING` state shows `ShimmerLoading` or `LoadingOverlay`, never blank
- [ ] `ApiStatus.FAILURE` state shows `ErrorStateWidget` with retry
- [ ] `ApiStatus.SUCCESS` with empty list shows `EmptyStateWidget`

**Code quality**
- [ ] No `print()` calls (use `debugPrint` or remove)
- [ ] No commented-out code committed
- [ ] No hardcoded strings — use constants or localization keys
- [ ] `Navigator.push()` not used — `context.goNamed(RouteNames.x)`
- [ ] No business logic inside view widgets

---

## 22. ARCHITECTURE DECISION LOG

| Decision | Rationale |
|---|---|
| Clean Architecture | Testability, team scalability, layer independence |
| BLoC over Provider/Riverpod | Explicit event flow, easier debugging, team standard |
| GoRouter | Deep linking, named routes, shell routes for nav bars |
| fpdart Either | Explicit error handling without try/catch in domain layer |
| Freezed | Immutable models, copy-with, union types, JSON generation |
| GetIt | Simple service locator, no widget tree coupling, fast |
| flutter_secure_storage | Encrypted token storage (Keychain/Keystore) |
| Dio over http | Interceptors, file upload, cancellation, timeouts |
| Extension-first UI | Removes nesting, reads like prose, enforces consistency |
| Custom widgets over raw Material | Design system coherence, one place to update styles |

---

*Last updated: 2026-05-19 — Review after each major dependency upgrade.*
