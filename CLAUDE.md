# CLAUDE.md — Flutter Template (Clean Architecture + GetX)

> **Role Context:** You are acting as a senior Flutter developer, architect, and team lead.
> This file is the authoritative guide for working in this repository. Read it in full before making any changes.

---

## 1. PROJECT IDENTITY

| Field | Value |
|-------|-------|
| **Name** | Flutter Template |
| **Purpose** | Production-ready starting point for Flutter apps |
| **Architecture** | Clean Architecture (Domain / Data / Presentation) |
| **State Management** | GetX — `GetxController` + `.obs` reactive state |
| **DI** | GetX built-in (`Get.put`, `Get.lazyPut`, `Bindings`) |
| **Navigation** | GetX — `GetPage`, `Get.toNamed()` |
| **HTTP** | Dio (^5.9.0) via `DioHelper` wrapper |
| **Models** | Freezed + json_serializable |
| **Functional** | fpdart (`Either<Failure, Success>`) |
| **Storage** | flutter_secure_storage (singleton `LocalStorage`) |
| **Code Gen** | Mason CLI bricks |

**This template is meant to be cloned and extended — never modify `core/` unless improving the shared infrastructure.**

---

## 2. DIRECTORY STRUCTURE (CANONICAL)

```
lib/
├── main.dart                        # Entry point — initializes AppBindings, runs GetMaterialApp
├── core/
│   ├── app_dependencies.dart        # AppBindings — global DI (Dio, Session, Theme, FilePicker)
│   ├── constants/                   # API endpoints, app constants, generated icons/images
│   ├── error/                       # Sealed domain-level Failure classes
│   ├── local_storage/               # FlutterSecureStorage singleton + StorageKeys
│   ├── networks/                    # Dio wrapper, interceptors, exception hierarchy
│   ├── services/                    # SessionController, SplashServices
│   ├── shared/                      # Abstract base classes (DataSource, Repository, Usecase)
│   ├── theme/                       # Colors, ThemeData, ThemeController (GetX), context extensions
│   ├── utils/                       # Extensions, validators, formatters, toast, usecase_executor
│   └── widgets/                     # Reusable UI components
├── features/
│   └── <feature_name>/
│       ├── <feature>_exports.dart   # Barrel export for the feature
│       ├── data/
│       │   ├── datasources/         # Remote datasource implementations
│       │   ├── models/
│       │   │   ├── request_models/  # Freezed request DTOs
│       │   │   └── response_models/ # Freezed response DTOs
│       │   └── repository_impl/     # Repository implementations
│       ├── domain/
│       │   ├── entities/            # Pure Dart domain entities
│       │   ├── repositories/        # Abstract repository interfaces
│       │   └── usecases/            # One class per use case
│       └── presentation/
│           └── <screen_name>/
│               ├── dependencies/    # GetX Binding — feature-scoped DI
│               ├── viewmodels/      # GetxController — business logic + reactive state
│               └── views/           # Screen widget(s)
└── routes/
    ├── route_names.dart             # RouteNames — string path constants
    ├── routes.dart                  # AppRoutes — List<GetPage>
    └── routes_exports.dart
```

---

## 3. ARCHITECTURAL RULES (ENFORCE STRICTLY)

### Layer dependency direction
```
Presentation → Domain ← Data
         Core (shared by all layers)
```

1. **Domain layer** — pure Dart only. No Flutter, no Dio, no GetX imports.
2. **Data layer** — imports Domain interfaces; implements them. Uses Freezed models.
3. **Presentation layer** — imports Domain entities and usecases only. Never imports Data layer directly.
4. **Core layer** — no feature-specific imports. Shared infrastructure only.

### Either / fpdart
- All repository methods return `Future<Either<Failure, T>>`.
- Usecases call the repository and return `Either<Failure, T>`.
- ViewModels call usecases via `executeUseCase()` from `core/utils/usecase_executor.dart`.

---

## 4. ADDING A NEW FEATURE (STEP-BY-STEP)

### Option A — Mason (preferred)
```bash
mason make create_feature
# Follow the prompts: feature name, screen name
```

### Option B — Manual steps

**Step 1: Domain layer**
```dart
// entities/product_entity.dart
class ProductEntity {
  final String id;
  final String name;
  const ProductEntity({required this.id, required this.name});
}

// repositories/i_product_repository.dart
abstract class IProductRepository {
  Future<Either<Failure, ProductEntity>> getProduct(String id);
}

// usecases/get_product_usecase.dart
class GetProductUsecase {
  final IProductRepository _repo;
  GetProductUsecase(this._repo);

  Future<Either<Failure, ProductEntity>> call(String id) => _repo.getProduct(id);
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
// datasources/product_remote_datasource.dart
abstract class IProductRemoteDatasource {
  Future<Product> getProduct(String id);
}

class ProductRemoteDatasourceImpl implements IProductRemoteDatasource {
  final DioHelper _dio;
  ProductRemoteDatasourceImpl(this._dio);

  @override
  Future<Product> getProduct(String id) async {
    final response = await _dio.getApi(endpoint: ApiEndPoints.product(id));
    return Product.fromJson(response.data);
  }
}
```

**Step 4: Data layer — repository implementation**
```dart
// repository_impl/product_repository_impl.dart
class ProductRepositoryImpl implements IProductRepository {
  final IProductRemoteDatasource _ds;
  ProductRepositoryImpl(this._ds);

  @override
  Future<Either<Failure, ProductEntity>> getProduct(String id) async {
    try {
      final model = await _ds.getProduct(id);
      return Right(ProductEntity(id: model.id, name: model.name));
    } on AppException catch (e) {
      return Left(ExceptionMapper.map(e));
    }
  }
}
```

**Step 5: Presentation — ViewModel**
```dart
// viewmodels/product_viewmodel.dart
class ProductViewModel extends GetxController {
  final GetProductUsecase _usecase;
  ProductViewModel(this._usecase);

  final RxBool isLoading = false.obs;
  final Rx<ProductEntity?> product = Rx(null);

  Future<void> fetchProduct(String id) async {
    await executeUseCase<ProductEntity>(
      useCase: () => _usecase(id),
      onSuccess: (entity) => product.value = entity,
      loadingState: isLoading,
    );
  }
}
```

**Step 6: Presentation — Binding**
```dart
// dependencies/product_binding.dart
class ProductBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<IProductRemoteDatasource>(
        () => ProductRemoteDatasourceImpl(Get.find()));
    Get.lazyPut<IProductRepository>(
        () => ProductRepositoryImpl(Get.find()));
    Get.lazyPut(() => GetProductUsecase(Get.find()));
    Get.lazyPut(() => ProductViewModel(Get.find()));
  }
}
```

**Step 7: Routes**
```dart
// routes/route_names.dart — add:
static const String product = '/product';

// routes/routes.dart — add to AppRoutes.routes:
GetPage(
  name: RouteNames.product,
  page: () => const ProductView(),
  binding: ProductBinding(),
),
```

Navigate to it:
```dart
Get.toNamed(RouteNames.product, arguments: {'id': productId});
```

**Step 8: Barrel exports**
```dart
// features/product/product_exports.dart
export 'data/datasources/product_remote_datasource.dart';
export 'data/models/response_models/product/product.dart';
export 'data/repository_impl/product_repository_impl.dart';
export 'domain/entities/product_entity.dart';
export 'domain/repositories/i_product_repository.dart';
export 'domain/usecases/get_product_usecase.dart';
export 'presentation/product/dependencies/product_binding.dart';
export 'presentation/product/viewmodels/product_viewmodel.dart';
export 'presentation/product/views/product_view.dart';
```

---

## 5. DEPENDENCY INJECTION CONVENTIONS

- **Global dependencies** (`AppBindings` in `core/app_dependencies.dart`):
  - Use `Get.put(..., permanent: true)` — lives for the entire app lifetime.
  - Register: Dio → DioHelper → SessionController → ThemeController.
- **Feature dependencies** (per-screen `Binding` classes):
  - Use `Get.lazyPut(() => ...)` — created on first access, disposed when the screen is popped.
  - Register in order: DataSource → Repository → Usecase → ViewModel.
- **Shared controllers** (FilePickerController, etc.):
  - Use `Get.lazyPut(..., fenix: true)` — recreated after disposal.
- **Access anywhere:**
  ```dart
  Get.find<ProductViewModel>()   // throws if not registered
  Get.find<DioHelper>()          // always available (permanent)
  ```
- Never call `Get.put` inside a widget's `build` method.

---

## 6. GETX VIEWMODEL PATTERNS

### ViewModel template
```dart
class ProductViewModel extends GetxController {
  final GetProductUsecase _usecase;
  ProductViewModel(this._usecase);

  // Reactive state — always use .obs
  final RxBool isLoading = false.obs;
  final Rx<ProductEntity?> product = Rx(null);
  final RxList<ProductEntity> products = <ProductEntity>[].obs;
  final RxString errorMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();
    fetchProduct('default-id');  // trigger on screen open
  }

  Future<void> fetchProduct(String id) async {
    await executeUseCase<ProductEntity>(
      useCase: () => _usecase(id),
      onSuccess: (entity) => product.value = entity,
      loadingState: isLoading,
      showError: true,  // auto-shows toast on failure
    );
  }
}
```

### Reactive UI — always use `Obx`
```dart
// Rebuilds only the wrapped subtree — keep Obx as narrow as possible
Obx(() => vm.isLoading.value
  ? const LoadingIndicator()
  : ProductCard(product: vm.product.value!),
)

// Full status pattern
Obx(() {
  if (vm.isLoading.value) return const LoadingIndicator();
  if (vm.product.value == null) return const EmptyStateWidget(title: 'No product');
  return ProductCard(product: vm.product.value!);
})
```

### Accessing ViewModel in a view
```dart
class ProductView extends StatelessWidget {
  const ProductView({super.key});

  @override
  Widget build(BuildContext context) {
    // Auto-injected by the route's Binding — just find it
    final vm = Get.find<ProductViewModel>();
    return Scaffold(
      appBar: CustomAppBar(title: 'Product'),
      body: Obx(() => vm.isLoading.value
          ? const LoadingIndicator()
          : _ProductBody(vm: vm)),
    );
  }
}
```

---

## 7. ERROR HANDLING CHAIN

```
DioException → AppException (in DioHelper)
    → Failure (in repository via ExceptionMapper)
    → Either.left(Failure) (returned to usecase → ViewModel)
    → executeUseCase onError / showError toast (in ViewModel)
    → RxString errorMessage / Obx UI update (in view)
```

**Failure subtypes** (`core/error/failures.dart`):
- `NetworkFailure` — "No internet connection"
- `TimeoutFailure` — "Request timed out"
- `ServerFailure` — "Server error, try again"
- `UnauthorizedFailure` — triggers auto-logout via `AuthInterceptor`
- `ValidationFailure` — inline field error
- `NotFoundFailure` — "Not found"
- `CacheFailure` — "Local data error"
- `UnknownFailure` — "Something went wrong"

---

## 8. `executeUseCase` HELPER

Always use this in ViewModels — never write manual try/catch loading state:

```dart
// core/utils/usecase_executor.dart
await executeUseCase<T>(
  useCase: () => _myUsecase(params),
  onSuccess: (data) {
    // handle success — update reactive state here
  },
  onError: (failure) {
    // optional: custom error handling beyond the toast
  },
  loadingState: isLoading,   // RxBool — toggled automatically
  showError: true,           // shows flushbar toast on failure (default: true)
);
```

---

## 9. NETWORK LAYER

`DioHelper` wraps all HTTP methods. Use it in datasource implementations:

```dart
// GET
final response = await _dio.getApi(endpoint: ApiEndPoints.products);

// POST with JSON body
final response = await _dio.postApi(
  endpoint: ApiEndPoints.login,
  body: request.toJson(),
);

// PUT / PATCH / DELETE
final response = await _dio.putApi(endpoint: ApiEndPoints.updateUser(id), body: body);
final response = await _dio.patchApi(endpoint: ApiEndPoints.patchUser(id), body: body);
final response = await _dio.deleteApi(endpoint: ApiEndPoints.deleteUser(id));

// File upload
final response = await _dio.uploadSingleFile(
  endpoint: ApiEndPoints.avatar,
  filePath: '/path/to/file.jpg',
  fieldName: 'avatar',
);
final response = await _dio.uploadMultipleFiles(
  endpoint: ApiEndPoints.attachments,
  filePaths: ['/path/a.jpg', '/path/b.pdf'],
);
```

Set base URL in `core/constants/api_endpoints.dart`:
```dart
static const baseUrl = 'https://api.yourapp.com/v1/';
```

The `AuthInterceptor` automatically:
- Attaches the Bearer token to every outgoing request.
- Intercepts 401 → clears `SessionController` → navigates to `RouteNames.signin`.

---

## 10. ROUTING

All routes are `GetPage` entries in `lib/routes/routes.dart`. Every non-trivial route has a `Binding`.

```dart
// Add a route
GetPage(
  name: RouteNames.product,
  page: () => const ProductView(),
  binding: ProductBinding(),
  transition: Transition.fadeIn,   // optional
),
```

Navigation API:
```dart
Get.toNamed(RouteNames.product);                         // push
Get.toNamed(RouteNames.product, arguments: {'id': id});  // push with args
Get.offNamed(RouteNames.home);                           // replace current
Get.offAllNamed(RouteNames.signin);                      // clear stack
Get.back();                                              // go back
Get.back(result: value);                                 // go back with result

// Read arguments in the destination view or ViewModel.onInit()
final args = Get.arguments as Map<String, dynamic>;
```

Never use `Navigator.push()` or `Navigator.of(context)` — always use `Get.*Named`.

---

## 11. THEME & STYLING

**Accessing theme in widgets** (via `BuildContext` extensions in `theme_utils.dart`):
```dart
context.primary        // brand color
context.error          // error color
context.surface        // surface/card color
context.textPrimary    // primary text color
context.isDark         // bool
context.bodyMedium     // TextStyle
context.titleLarge     // TextStyle
context.screenWidth    // double
context.screenHeight   // double
```

**Toggling theme** via `ThemeController`:
```dart
ThemeController.to.toggleTheme();
ThemeController.to.setTheme(isDark: true);
ThemeController.to.isDarkMode.value  // read current
```

**Colors:** All defined in `AppColors` — use semantic names (`AppColors.success`, `AppColors.warning`) over raw hex.

**Typography:** Google Fonts (Roboto + Montserrat). Use theme text styles — never hardcode font sizes.

---

## 12. LOCAL STORAGE

```dart
// Read
final token = await storage.readValues(StorageKeys.token);

// Write
await storage.setValues(StorageKeys.token, accessToken);

// Delete one
await storage.clearValues(StorageKeys.token);

// Clear all (logout)
await storage.clearAll();
```

**StorageKeys constants** (`core/local_storage/storage.dart`):
- `loggedIn`, `token`, `refreshToken`, `userId`, `userDetails`, `isDarkMode`

---

## 13. AVAILABLE UTILITIES

### Validators
```dart
Validator.email(value)
Validator.password(value)      // strong password check
Validator.phone(value)
Validator.required(value)
Validator.minLength(value, 6)
```

### String extensions
```dart
'hello'.capitalize          // 'Hello'
'test@email.com'.isEmail    // true
'+923001234567'.isPhone     // true
```

### DateTime extensions
```dart
DateTime.now().timeAgo      // '2 hours ago'
date.formatDate             // '14 May 2026'
date.isToday                // true
```

### Type conversion (null-safe)
```dart
dynamic val = '42';
val.safeToInt      // 42
val.safeToDouble   // 42.0
```

### Toasts (`AppToastsUtils`)
```dart
AppToastsUtils.showSuccessTop(context, 'Saved!')
AppToastsUtils.showErrorTop(context, 'Failed!')
AppToastsUtils.showWarningTop(context, 'Check input')
```

### Reusable widgets
```dart
CustomButton(text: 'Submit', onPressed: fn, isLoading: vm.isLoading.value)
CustomTextField(label: 'Email', controller: ctrl, validator: Validator.email)
CustomAppBar(title: 'Screen')
LoadingIndicator()
LoadingPopup()
CustomDropdown(...)
CustomSearchField(onChanged: fn)
```

---

## 14. CODE GENERATION

```bash
# Generate Freezed models + JSON
dart run build_runner build --delete-conflicting-outputs

# Watch mode during development
dart run build_runner watch --delete-conflicting-outputs

# Mason — create full feature scaffold
mason make create_feature

# Mason — add a screen to an existing feature
mason make add_screen

# Mason — generate project structure from scratch
mason make flutter_architecture

# Mason — generate asset constants (run after adding new assets)
mason make asset_generator

# Mason — generate barrel exports
mason make export_generator

# Mason — add a constant to core/constants/
mason make add_constant
```

---

## 15. FILE NAMING CONVENTIONS

| Type | Convention | Example |
|------|-----------|---------|
| Files | `snake_case.dart` | `product_viewmodel.dart` |
| Classes | `PascalCase` | `ProductViewModel` |
| Variables/methods | `camelCase` | `fetchProductById` |
| Constants | `camelCase` | `baseUrl` |
| Enums | `PascalCase` + values `camelCase` | `ApiStatus.loading` |
| Private members | `_camelCase` | `_usecase` |
| Barrel files | `<feature>_exports.dart` | `auth_exports.dart` |
| Binding files | `<screen>_binding.dart` | `signin_binding.dart` |
| ViewModel files | `<screen>_viewmodel.dart` | `signin_viewmodel.dart` |

---

## 16. COMMON ANTI-PATTERNS TO AVOID

| Anti-pattern | Correct approach |
|---|---|
| Importing Data layer from Presentation | Import Domain only |
| `Get.put(...)` inside `build()` | Use `Bindings` or `onInit()` |
| `setState` in views | Use `.obs` + `Obx` |
| Business logic in View widgets | Move to ViewModel |
| Direct Dio calls in ViewModel | ViewModel → Usecase → Repository → Datasource |
| Manual try/catch in ViewModel | Use `executeUseCase()` |
| Hardcoded colors (`Colors.red`) | Use `AppColors.*` or `context.primary` |
| Hardcoded font sizes | Use `context.bodyMedium.copyWith(...)` |
| `print()` statements | Use `Prints.log()` or remove for release |
| `Navigator.push()` for navigation | Use `Get.toNamed(RouteNames.x)` |
| `Get.find()` before registration | Ensure Binding is attached to route |
| Registering ViewModels as `permanent: true` | Only global controllers are permanent |

---

## 17. TESTING CONVENTIONS

```
test/
├── unit/
│   ├── core/
│   └── features/<feature>/
│       ├── domain/          # Usecase tests (mock repository)
│       ├── data/            # Repository impl tests (mock datasource)
│       └── presentation/    # ViewModel tests (mock usecase)
├── widget/
│   └── features/<feature>/  # Widget tests with Get.put() in setUp
└── integration/
    └── app_test.dart
```

**ViewModel test pattern:**
```dart
@GenerateMocks([IProductRepository])
void main() {
  late MockIProductRepository mockRepo;
  late GetProductUsecase usecase;
  late ProductViewModel viewModel;

  setUp(() {
    mockRepo = MockIProductRepository();
    usecase = GetProductUsecase(mockRepo);
    viewModel = ProductViewModel(usecase);
  });

  tearDown(() => Get.reset());

  test('fetchProduct sets product on success', () async {
    when(mockRepo.getProduct('1'))
        .thenAnswer((_) async => Right(ProductEntity(id: '1', name: 'Test')));

    await viewModel.fetchProduct('1');

    expect(viewModel.product.value?.id, '1');
    expect(viewModel.isLoading.value, false);
  });

  test('fetchProduct keeps product null on failure', () async {
    when(mockRepo.getProduct('1'))
        .thenAnswer((_) async => Left(ServerFailure('Error')));

    await viewModel.fetchProduct('1');

    expect(viewModel.product.value, isNull);
    expect(viewModel.isLoading.value, false);
  });
}
```

---

## 18. ENVIRONMENT CONFIGURATION

Set your API base URL before starting:
```dart
// lib/core/constants/api_endpoints.dart
static const baseUrl = 'https://api.yourapp.com/v1/';
```

For multi-environment support:
```bash
# macOS/Linux
flutter run --dart-define=ENV=staging --dart-define=BASE_URL=https://staging.api.com

# Windows PowerShell
flutter run --dart-define=ENV=staging --dart-define=BASE_URL=https://staging.api.com
```

Read in Dart:
```dart
const env = String.fromEnvironment('ENV', defaultValue: 'dev');
const baseUrl = String.fromEnvironment('BASE_URL', defaultValue: 'http://localhost:3000');
```

---

## 19. KEY DEPENDENCY VERSIONS

```yaml
get: ^4.7.2
dio: ^5.9.0
freezed_annotation: ^3.1.0
json_annotation: ^4.9.0
fpdart: ^1.2.0
flutter_secure_storage: ^9.2.4
google_fonts: ^6.3.2
cached_network_image: ^3.4.1
another_flushbar: ^1.12.32
image_picker: ^1.2.1
file_picker: ^10.3.8
intl: ^0.20.2
iconsax: ^0.0.8
# Dev
freezed: ^3.2.3
json_serializable: ^6.9.4
build_runner: ^2.8.0
mason: ^0.1.1
```

---

## 20. RECOMMENDED IMPROVEMENTS (ROADMAP)

When extending this template for a real project, add in this order:

1. **Flavors** — `dev`, `staging`, `prod` build configurations
2. **Localization** — `flutter_localizations` + `intl` ARB files (`intl` is already imported)
3. **Unit tests** — ViewModel tests and usecase tests with Mockito/Mocktail
4. **CI/CD** — GitHub Actions: lint, test, build APK/IPA
5. **Crashlytics** — Firebase crash reporting in release builds
6. **Analytics** — Firebase Analytics event tracking
7. **Push notifications** — FCM setup
8. **Offline support** — Hive/Isar local cache layer in the Data layer
9. **Accessibility** — Semantics labels on custom widgets
10. **Performance** — `DevTools` profiling baseline before shipping

### Widgets to add to `core/widgets/`

| Widget | Purpose |
|---|---|
| `AppNetworkImage` | `CachedNetworkImage` with shimmer placeholder + error fallback |
| `SectionHeader` | Bold label + optional trailing action button |
| `StatusChip` | Colored rounded chip for order/user statuses |
| `AppBottomSheet` | `showModalBottomSheet` wrapper with handle bar |
| `AppDialog` | `showDialog` wrapper with title/body/confirm-cancel |
| `AppListTile` | Themed `ListTile` for settings/menu screens |
| `PinCodeField` | 4/6-digit OTP input row |
| `QuantitySelector` | `−` / value / `+` row with min/max guard |

### Utils to add to `core/utils/`

| Util | Purpose |
|---|---|
| `ClipboardUtils` | `copy(context, text)` — copies + shows toast |
| `LaunchUtils` | `url()`, `phone()`, `email()` — opens external apps |
| `PermissionUtils` | Camera, location, notification permission helpers |
| `BiometricUtils` | Fingerprint/Face ID gate |

### Mason bricks to add

| Brick | What it generates |
|---|---|
| `add_model` | Freezed request + response model pair in the correct feature folder |
| `add_usecase` | Usecase class + wires into Binding + repository method stub |
| `generate_tests` | ViewModel test scaffold with mock repo, happy-path + failure stubs |

---

## 21. UI CODING STANDARDS (ENFORCE ON EVERY VIEW)

### 21.1 Always use custom widgets — never raw Material widgets

| Instead of | Write |
|---|---|
| `ElevatedButton(...)` | `CustomButton(text:, onPressed:, isLoading:)` |
| `TextField` / `TextFormField` | `CustomTextField(label:, controller:, validator:)` |
| `AppBar(...)` | `CustomAppBar(title:)` |
| `CircularProgressIndicator()` | `LoadingIndicator()` |
| `DropdownButtonFormField` | `CustomDropdown(...)` |
| Raw `TextField` for search | `CustomSearchField(onChanged:)` |

### 21.2 Use widget utilities over raw Flutter constructs

| Instead of | Write |
|---|---|
| `SizedBox(height: 16)` | `heightBox(16)` |
| `SizedBox(width: 8)` | `widthBox(8)` |
| `Center(child: x)` | `x.center()` |
| `Padding(padding: EdgeInsets.all(16), child: x)` | `x.withPadding(EdgeInsets.all(16))` |
| `Expanded(child: x)` | `x.expanded()` |
| `GestureDetector(onTap: fn, child: x)` | `x.onTap(fn)` |
| `Theme.of(context).colorScheme.primary` | `context.primary` |
| `Theme.of(context).textTheme.bodyMedium` | `context.bodyMedium` |
| `MediaQuery.of(context).size.width` | `context.screenWidth` |

### 21.3 Reactive UI — keep `Obx` as narrow as possible

```dart
// Correct — wraps only what needs to rebuild
Obx(() => vm.isLoading.value
  ? const LoadingIndicator()
  : _ProductBody(product: vm.product.value!),
)

// Correct — full status switch
Obx(() {
  if (vm.isLoading.value) return const LoadingIndicator();
  if (vm.products.isEmpty) return const EmptyStateWidget(title: 'No products');
  return _ProductList(items: vm.products);
})

// Wrong — wrapping the entire Scaffold in Obx
Obx(() => Scaffold(...))  // rebuilds everything on any state change
```

### 21.4 Prefer `const` constructors everywhere possible

```dart
// Correct
const Text('Hello')
const SizedBox(height: 16)
const EdgeInsets.all(16)
const Icon(Icons.check)

// Wrong — pointless allocation
Text('Hello')
SizedBox(height: 16)
```

---

## 22. SELF-AUDIT CHECKLIST (run before marking any PR ready)

**Architecture**
- [ ] No Data layer imports in Presentation layer
- [ ] Domain layer has zero Flutter/Dio/GetX imports
- [ ] All repository methods return `Future<Either<Failure, T>>`
- [ ] ViewModels are registered with `Get.lazyPut` in a `Binding`, not `Get.put(..., permanent: true)`
- [ ] `Binding` is attached to the route's `GetPage`, not instantiated inside the widget tree

**UI**
- [ ] No raw `ElevatedButton`, `TextField`, `AppBar`, `CircularProgressIndicator` in feature views
- [ ] No `SizedBox(height: x)` — use `heightBox(x)` / `SizedBox(width: x)` — use `widthBox(x)`
- [ ] Colors come from `context.*` or `AppColors.*`, never raw `Colors.*`
- [ ] Text styles come from `context.bodyMedium` etc., never hardcoded font sizes
- [ ] Every `const`-eligible widget has the `const` keyword
- [ ] Loading state shows `LoadingIndicator()` or `LoadingPopup()`, never a blank screen
- [ ] Error state surface the error message (toast via `executeUseCase` or inline)
- [ ] Empty list state shows a meaningful empty UI, not a blank screen

**Code quality**
- [ ] No `print()` calls — use `Prints.log()` or remove
- [ ] No commented-out code committed
- [ ] No business logic inside view widgets
- [ ] `Navigator.push()` not used — always `Get.toNamed(RouteNames.x)`
- [ ] No `Get.put(...)` calls inside `build()` methods

---

## 23. ARCHITECTURE DECISION LOG

| Decision | Rationale |
|---|---|
| Clean Architecture | Testability, team scalability, layer independence |
| GetX over BLoC/Riverpod | Single package for state, DI, and navigation; lower boilerplate |
| GetX Bindings for DI | Lazy instantiation + auto-disposal when screen is popped |
| fpdart Either | Explicit error handling without try/catch in domain layer |
| Freezed | Immutable models, copyWith, union types, JSON generation |
| flutter_secure_storage | Encrypted token storage (Keychain on iOS, Keystore on Android) |
| Dio over http | Interceptors, file upload, cancellation, timeouts |
| Custom widgets over raw Material | Design system coherence — one place to update styles |
| Barrel exports per feature | Single import line per feature in consuming files |

---

*Last updated: 2026-05-20 — Review after each major dependency upgrade.*
