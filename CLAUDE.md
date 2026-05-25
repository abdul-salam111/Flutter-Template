# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

> **Role:** Senior Flutter developer, architect, and team lead.

---

## 1. STACK

| Concern | Library |
|---|---|
| Architecture | Clean Architecture (Domain / Data / Presentation) |
| State & DI & Nav | GetX (`GetxController`, `Bindings`, `Get.toNamed`) |
| HTTP | Dio via `DioHelper` wrapper |
| Models | Freezed + json_serializable |
| Error handling | fpdart `Either<Failure, T>` |
| Storage | `flutter_secure_storage` via `LocalStorage` singleton |
| Scaffold | Mason CLI bricks |

---

## 2. COMMANDS

```bash
# Run
flutter run

# Lint
flutter analyze

# Tests
flutter test
flutter test test/unit/features/auth/domain/signin_usecase_test.dart  # single file

# Code generation (Freezed models)
dart run build_runner build --delete-conflicting-outputs
dart run build_runner watch --delete-conflicting-outputs

# Mason scaffolding
mason make create_feature      # full feature scaffold
mason make add_screen           # add screen to existing feature
mason make asset_generator      # regenerate asset constants after adding images/icons
mason make export_generator     # regenerate barrel exports
mason make add_constant         # add a constant to core/constants/
mason make flutter_architecture # scaffold the full core architecture from scratch
```

---

## 3. DIRECTORY STRUCTURE

```
lib/
├── main.dart                         # Entry: AppBindings.dependencies() then GetMaterialApp
├── core/
│   ├── app_dependencies.dart         # AppBindings — global DI (Dio, Session, Theme, FilePicker)
│   ├── constants/                    # API endpoints, app constants, generated icons/images
│   ├── error/failures.dart           # Sealed Failure hierarchy (domain-only, no imports)
│   ├── local_storage/storage.dart    # LocalStorage singleton + StorageKeys
│   ├── networks/                     # DioHelper, interceptors, AppException types, exception_mapper
│   ├── services/session_manager.dart # SessionController singleton (access via SessionController.instance)
│   ├── services/splash_services.dart # SplashServices — handles post-splash navigation
│   ├── shared/                       # Base classes, base usecase/repo/datasource interfaces
│   ├── utils/usecase_executor.dart   # executeUseCase helper (core/shared re-exports this)
│   ├── theme/                        # ThemeController, AppColors, BuildContext extensions
│   ├── utils/                        # extensions.dart, widget_utils.dart, validators, toasts
│   └── widgets/                      # All reusable UI components
├── features/
│   └── <feature>/
│       ├── <feature>_exports.dart    # Barrel export
│       ├── data/
│       │   ├── datasources/
│       │   ├── models/{request_models,response_models}/
│       │   └── repository_impl/
│       ├── domain/
│       │   ├── entities/
│       │   ├── repositories/         # Abstract interfaces
│       │   └── usecases/
│       └── presentation/<screen>/
│           ├── dependencies/         # GetX Binding
│           ├── viewmodels/
│           └── views/
└── routes/
    ├── route_names.dart              # RouteNames string constants
    └── routes.dart                   # AppRoutes — List<GetPage>
```

---

## 4. ARCHITECTURE RULES

**Layer dependency direction:** `Presentation → Domain ← Data`, `Core` shared by all.

1. **Domain** — pure Dart only. No Flutter, Dio, or GetX imports.
2. **Data** — implements Domain interfaces; uses Freezed models; converts `AppException → Failure` via `.toFailure()` extension (from `exception_mapper.dart`).
3. **Presentation** — imports Domain entities/usecases only. Never imports Data layer.
4. **Core** — no feature-specific imports.

All repository methods return `Future<Either<Failure, T>>`.

---

## 5. ADDING A FEATURE

### Step 1: Domain
```dart
// entities/product_entity.dart
class ProductEntity { final String id; final String name; ... }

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

### Step 2: Data — Freezed model
```dart
@freezed
class Product with _$Product {
  const factory Product({
    required String id,
    @JsonKey(name: 'product_name') required String name,
  }) = _Product;
  factory Product.fromJson(Map<String, dynamic> json) => _$ProductFromJson(json);
}
```
Run: `dart run build_runner build --delete-conflicting-outputs`

### Step 3: Data — Datasource & Repository
```dart
class ProductRemoteDatasourceImpl implements IProductRemoteDatasource {
  final DioHelper _dio;
  ProductRemoteDatasourceImpl(this._dio);

  Future<Product> getProduct(String id) async {
    final data = await _dio.getApi(url: ApiEndPoints.product(id));
    return Product.fromJson(data);
  }
}

class ProductRepositoryImpl implements IProductRepository {
  final IProductRemoteDatasource _ds;
  ProductRepositoryImpl(this._ds);

  Future<Either<Failure, ProductEntity>> getProduct(String id) async {
    try {
      final model = await _ds.getProduct(id);
      return Right(ProductEntity(id: model.id, name: model.name));
    } on AppException catch (e) {
      return Left(e.toFailure());  // extension from exception_mapper.dart
    }
  }
}
```

### Step 4: Presentation — ViewModel & Binding
```dart
class ProductViewModel extends GetxController {
  final GetProductUsecase _usecase;
  ProductViewModel(this._usecase);

  final RxBool isLoading = false.obs;
  final Rx<ProductEntity?> product = Rx(null);

  @override
  void onInit() { super.onInit(); fetchProduct('default-id'); }

  Future<void> fetchProduct(String id) async {
    await executeUseCase<ProductEntity>(
      useCase: () => _usecase(id),
      onSuccess: (entity) => product.value = entity,
      loadingState: isLoading,
    );
  }
}

class ProductBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<IProductRemoteDatasource>(() => ProductRemoteDatasourceImpl(Get.find()));
    Get.lazyPut<IProductRepository>(() => ProductRepositoryImpl(Get.find()));
    Get.lazyPut(() => GetProductUsecase(Get.find()));
    Get.lazyPut(() => ProductViewModel(Get.find()));
  }
}
```

### Step 5: Route + View
```dart
// route_names.dart
static const String product = '/product';

// routes.dart
GetPage(name: RouteNames.product, page: () => const ProductView(), binding: ProductBinding()),
```

**Prefer `GetView<VM>` for views** — provides a `controller` getter automatically:
```dart
class ProductView extends GetView<ProductViewModel> {
  const ProductView({super.key});

  @override
  Widget build(BuildContext context) {
    return UnfocusWrapper(   // dismisses keyboard on tap outside
      child: Scaffold(
        appBar: CustomAppBar(title: 'Product'),
        body: Obx(() {
          if (controller.isLoading.value) return const LoadingIndicator();
          if (controller.product.value == null) return const EmptyStateWidget(title: 'No product');
          return _ProductBody(vm: controller);
        }),
      ),
    );
  }
}
```

### Step 6: Barrel exports
```dart
// features/product/product_exports.dart
export 'data/datasources/...';
export 'data/models/...';
export 'data/repository_impl/...';
export 'domain/entities/...';
export 'domain/repositories/...';
export 'domain/usecases/...';
export 'presentation/product/dependencies/...';
export 'presentation/product/viewmodels/...';
export 'presentation/product/views/...';
```

---

## 6. DEPENDENCY INJECTION

| Scope | Method | Lifetime |
|---|---|---|
| Global (Dio, Session, Theme) | `Get.put(..., permanent: true)` | App lifetime |
| Feature (DS → Repo → Usecase → VM) | `Get.lazyPut(() => ...)` | Until screen popped |
| Shared cross-feature | `Get.lazyPut(..., fenix: true)` | Recreated after disposal |

Registration order in `Binding`: DataSource → Repository → Usecase → ViewModel.
Never call `Get.put` inside `build()`.

> **`SessionController` is a Dart singleton** — use `SessionController.instance` directly, not `Get.find<SessionController>()`. It is registered with `Get.put(..., permanent: true)` in `AppBindings` only to satisfy Dio's `AuthInterceptor` which reads the token from the singleton.

---

## 7. `executeUseCase` HELPER

```dart
await executeUseCase<T>(
  useCase: () => _myUsecase(params),
  onSuccess: (data) { /* update reactive state */ },
  onError: (failure) { /* optional extra handling */ },
  loadingState: isLoading,   // RxBool — toggled automatically
  showError: true,           // default true — auto-shows toast on failure
);
```

---

## 8. NETWORK LAYER (`DioHelper`)

> **Parameter names are `url:` and `requestBody:` — not `endpoint:` / `body:`.**

```dart
final data = await _dio.getApi(url: ApiEndPoints.products);
final data = await _dio.getApi(url: ApiEndPoints.search, queryParameters: {'q': query});

final data = await _dio.postApi(url: ApiEndPoints.login, requestBody: request.toJson());
final data = await _dio.putApi(url: ApiEndPoints.updateUser(id), requestBody: body);
final data = await _dio.patchApi(url: ApiEndPoints.patchUser(id), requestBody: body);
final data = await _dio.deleteApi(url: ApiEndPoints.deleteUser(id));

// File upload
await _dio.uploadSingleFile(url: ApiEndPoints.avatar, fieldName: 'avatar', filePath: '/path/file.jpg');
await _dio.uploadMultipleFiles(url: ApiEndPoints.attachments, fieldName: 'files', filePaths: [...]);

// Multipart with mixed fields + files
await _dio.sendMultipartRequest(
  url: ApiEndPoints.upload,
  fields: {'title': 'Photo'},
  files: [FileUploadModel(fieldName: 'file', filePath: '/path/file.jpg')],
  onSendProgress: (sent, total) => ...,
);
```

Set base URL in `lib/core/constants/api_endpoints.dart` → `static const baseUrl = '...'`.

`AuthInterceptor` auto-attaches `Bearer` token and handles 401 → clears session → `Get.offAllNamed(RouteNames.signin)`.

---

## 9. ERROR HANDLING CHAIN

```
DioException → AppException (in DioHelper._handleDioError)
    → e.toFailure()  (AppExceptionToFailure extension in exception_mapper.dart)
    → Left(Failure) returned from repository
    → executeUseCase showError toast / onError callback in ViewModel
```

**Failure types** (`core/error/failures.dart`):
`NetworkFailure`, `TimeoutFailure`, `ServerFailure(message, statusCode?)`,
`UnauthorizedFailure`, `ForbiddenFailure`, `NotFoundFailure`,
`ValidationFailure`, `RateLimitFailure`, `CacheFailure`, `UnknownFailure`

---

## 10. ROUTING

```dart
Get.toNamed(RouteNames.product);
Get.toNamed(RouteNames.product, arguments: {'id': id});
Get.offNamed(RouteNames.home);       // replace current
Get.offAllNamed(RouteNames.signin);  // clear stack
Get.back();
Get.back(result: value);

// Read arguments (in ViewModel.onInit or view)
final args = Get.arguments as Map<String, dynamic>;
```

Never use `Navigator.push()`.

---

## 11. THEME & STYLING

**Context color extensions** (`theme_utils.dart`):
```dart
context.primary / context.secondary / context.tertiary
context.success / context.error / context.warning / context.info
context.background / context.surface / context.surfaceElevated
context.textPrimary / context.textSecondary / context.textDisabled
context.border / context.divider / context.overlay
context.isDark  // bool
```

**Context text style extensions** — full M3 scale:
`context.displayLarge/Medium/Small`, `context.headlineLarge/Medium/Small`,
`context.titleLarge/Medium/Small`, `context.bodyLarge/Medium/Small`, `context.labelLarge/Medium/Small`

**ThemeController:**
```dart
ThemeController.to.toggleTheme();
ThemeController.to.setTheme(true);   // true = dark
ThemeController.to.isDarkMode        // bool
```

Colors: `AppColors.*`. Never hardcode `Colors.*` or raw font sizes.

---

## 12. LOCAL STORAGE

```dart
await storage.setValues(StorageKeys.token, accessToken);
final token = await storage.readValues(StorageKeys.token);  // String?
await storage.clearValues(StorageKeys.token);
await storage.clearAll();   // logout
```

`StorageKeys`: `loggedIn`, `token`, `refreshToken`, `userId`, `userDetails`, `isDarkMode`

---

## 13. UTILITIES

### Spacing helpers (`extensions.dart`)
```dart
heightBox(16)   // SizedBox(height: 16)
widthBox(8)     // SizedBox(width: 8)
```

### Widget extensions (`widget_utils.dart`) — chainable on any `Widget`
`.center()`, `.expanded(flex?)`, `.flexible(flex?, fit?)`, `.withPadding(EdgeInsets)`,
`.withMargin(EdgeInsets)`, `.onTap(fn)`, `.onLongPress(fn)`, `.onDoubleTap(fn)`,
`.showIf(bool)`, `.visible(bool, replacement?)`, `.withSize(width?, height?)`,
`.withBorder(color, width, borderRadius?)`, `.withBackground(color, borderRadius?)`,
`.withHero(tag:)`, `.withRoundedCorners(radius)`, `.withOpacity(opacity)`,
`.withShadow(...)`, `.scrollable()`, `.safeArea(...)`, `.absorbPointer()`,
`.ignorePointer()`, `.fitted(fit?)`, `.clipOval()`, `.asCard(...)`,
`.align(alignment)`, `.container(...)`, `.color(color)`,
`.withFadeAnimation(controller)`, `.withScaleAnimation(scale)`,
`.withSlideAnimation(position)`, `.withRotation(angle)`,
`.positioned(top?, bottom?, left?, right?)`, `.withAspectRatio(ratio)`,
`.constrained(minWidth?, maxWidth?, ...)`, `.intrinsicHeight()`, `.intrinsicWidth()`

### Toasts — **no `BuildContext` needed**, uses `Get.context` internally
```dart
AppToastsUtils.showSuccessTop(message);
AppToastsUtils.showErrorTop(message);
AppToastsUtils.show(message: '...', type: ToastType.warning, position: ToastPosition.bottom);
AppToastsUtils.showLoading('Processing...');   // persistent with progress bar
AppToastsUtils.showWithAction(message: '...', actionText: 'Undo', onActionPressed: fn);
AppToastsUtils.dismissCurrent();
```

### Validators
```dart
Validator.email(value) / Validator.password(value) / Validator.phone(value)
Validator.required(value) / Validator.minLength(value, 6)
```

### Logging (use instead of `print()`)
```dart
printValue(value, tag: 'TAG');   // pretty-prints JSON or primitives, debug-only
```

---

## 14. CORE WIDGETS REFERENCE

```dart
// Forms & inputs
CustomButton(text: 'Submit', onPressed: fn, isLoading: vm.isLoading.value)
CustomTextFormField(label: 'Email', hintText: '...', controller: ctrl, validator: Validator.email)
CustomAppBar(title: 'Screen')
CustomDropdown(...)
CustomSearchField(onChanged: fn)
DebouncedTextField(onChanged: fn, debounceDuration: Duration(milliseconds: 500))

// State
LoadingIndicator()                                    // inline spinner
LoadingPopup()                                        // blocking overlay popup
EmptyStateWidget(title: '...', icon: Icons.inbox, subtitle: '...', action: widget)
ErrorStateWidget(message: '...', onRetry: fn)
LoadingStack(isLoading: bool, child: ...)             // Stack overlay
LoadingOverlay(isLoading: bool, child: ...)           // Stack overlay with custom color/widget
ShimmerLoading(isLoading: bool, child: ...)           // skeleton shimmer
PlaceholderBox(width: ..., height: ..., text: ...)    // dev placeholder           // skeleton shimmer

// Layout helpers
UnfocusWrapper(child: Scaffold(...))                  // dismiss keyboard on tap outside
CardWrapper(child: ..., onTap: fn, borderRadius: 12)
DividerWithText(text: 'OR')
GradientContainer(colors: [...], child: ...)
PullToRefreshWrapper(onRefresh: fn, child: ...)
ScrollToHide(controller: scrollCtrl, child: bottomBar)
StatusBarColor(color: color, child: ...)

// Builders
AsyncBuilder<T>(future: fut, builder: (ctx, data) => ..., loading: ..., error: ...)
StreamBuilderWrapper<T>(stream: s, builder: (ctx, data) => ...)
ResponsiveBuilder(mobile: ..., tablet: ..., desktop: ...)
AnimatedVisibility(visible: bool, child: ...)

// Wrappers
ConditionalWrapper(condition: bool, wrapper: (child) => ..., child: ...)
SafeAreaWrapper(child: ..., top: true, bottom: true)
PaddingWrapper(child: ..., all: 16)
KeyboardDismisser(child: ...)
```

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

Keep `Obx` as narrow as possible — wrap only the subtree that reads reactive state, never the entire `Scaffold`.
Prefer `const` constructors everywhere eligible.

---

## 16. FILE NAMING

| Type | Convention | Example |
|---|---|---|
| Files | `snake_case.dart` | `product_viewmodel.dart` |
| Classes | `PascalCase` | `ProductViewModel` |
| Variables/methods | `camelCase` | `fetchProductById` |
| Barrel files | `<feature>_exports.dart` | `auth_exports.dart` |
| Bindings | `<screen>_binding.dart` | `signin_binding.dart` |
| ViewModels | `<screen>_viewmodel.dart` | `signin_viewmodel.dart` |

---

## 17. TESTING

```
test/
├── unit/features/<feature>/
│   ├── domain/       # Usecase tests — mock repository with Mockito
│   ├── data/         # Repository impl tests — mock datasource
│   └── presentation/ # ViewModel tests — mock usecase
└── widget/features/<feature>/
```

```dart
setUp(() {
  mockRepo = MockIProductRepository();
  viewModel = ProductViewModel(GetProductUsecase(mockRepo));
});
tearDown(() => Get.reset());  // always reset GetX between tests
```

---

## 18. SELF-AUDIT CHECKLIST

**Architecture**
- [ ] No Data layer imports in Presentation layer
- [ ] Domain layer has zero Flutter/Dio/GetX imports
- [ ] All repository methods return `Future<Either<Failure, T>>`
- [ ] ViewModels use `Get.lazyPut` in a `Binding`, not `Get.put(..., permanent: true)`

**UI**
- [ ] No raw `ElevatedButton`, `TextField`, `AppBar`, `CircularProgressIndicator` in feature views
- [ ] No `SizedBox(height/width: x)` — use `heightBox`/`widthBox`
- [ ] Colors from `context.*` or `AppColors.*`, never `Colors.*`
- [ ] Text styles from `context.bodyMedium` etc., never hardcoded sizes
- [ ] Every `const`-eligible widget has the `const` keyword
- [ ] Loading state shows `LoadingIndicator()`, error state surfaces message, empty list shows `EmptyStateWidget`

**Code quality**
- [ ] No `print()` calls — use `printValue()` or remove
- [ ] No commented-out code committed
- [ ] No business logic inside view widgets
- [ ] `Navigator.push()` not used — always `Get.toNamed(RouteNames.x)`

---

*Last updated: 2026-05-25 (verified against codebase)*
