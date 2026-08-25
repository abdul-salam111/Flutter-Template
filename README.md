# Flutter Template — Clean Architecture + GetX

A production-ready Flutter template with Clean Architecture, GetX state management & navigation, Dio networking, and Mason code generation. Clone once, ship apps forever.

---

## Features

- **Clean Architecture** — Domain / Data / Presentation layers with strict dependency rules
- **GetX** — Reactive state management, dependency injection, and navigation in one package
- **Dio** — HTTP client with interceptors, file upload, and auto error mapping
- **Freezed + json_serializable** — Immutable models with JSON and `copyWith`
- **fpdart** — `Either<Failure, Success>` for explicit error handling in the domain layer
- **flutter_secure_storage** — Encrypted token storage (Keychain on iOS, Keystore on Android)
- **Light / Dark theme** — `ThemeController` (GetX) with persistence
- **Mason CLI bricks** — Scaffold features, screens, and barrel exports in seconds
- **Comprehensive utilities** — Date, currency, validators, extensions, type converters

---

## Prerequisites

| Tool | Version | Install |
|------|---------|---------|
| Flutter SDK | >= 3.10.0 | [flutter.dev/install](https://flutter.dev/docs/get-started/install) |
| Dart SDK | >= 3.0.0 | Bundled with Flutter |
| Mason CLI | latest | `dart pub global activate mason_cli` |
| Git | any | [git-scm.com](https://git-scm.com) |

> **Note:** Run `flutter doctor` after installation to verify your environment.

---

## Quick Start

### macOS / Linux

```bash
# 1. Clone the template into your new project folder
git clone https://github.com/abdul-salam111/Flutter-Template.git my_new_app
cd my_new_app

# 2. Disconnect from the template's git history
rm -rf .git

# 3. Install dependencies
flutter pub get

# 4. Install Mason bricks
dart pub global activate mason_cli   # skip if already installed
mason get

# 5. Run code generation (Freezed / json_serializable)
dart run build_runner build --delete-conflicting-outputs

# 6. Run the app
flutter run
```

### Windows (PowerShell)

```powershell
# 1. Clone the template into your new project folder
git clone https://github.com/abdul-salam111/Flutter-Template.git my_new_app
cd my_new_app

# 2. Disconnect from the template's git history
Remove-Item -Recurse -Force .git

# 3. Install dependencies
flutter pub get

# 4. Install Mason bricks
dart pub global activate mason_cli   # skip if already installed
mason get

# 5. Run code generation (Freezed / json_serializable)
dart run build_runner build --delete-conflicting-outputs

# 6. Run the app
flutter run
```

---

## Setting Up a New Project from This Template

### Step 1 — Rename the App

**macOS / Linux:**
```bash
dart pub global activate rename
dart pub global run rename setAppName --targets ios,android --value "My App"
flutter pub global run change_app_package_name:main com.yourcompany.myapp
```

**Windows (PowerShell):**
```powershell
dart pub global activate rename
dart pub global run rename setAppName --targets ios,android --value "My App"
flutter pub global run change_app_package_name:main com.yourcompany.myapp
```

> **Android:** Also update `applicationId` in `android/app/build.gradle.kts`.
> **iOS:** Also update the Bundle Identifier in Xcode → Runner → Signing & Capabilities.

### Step 2 — Set Your API Base URL

Open `lib/core/constants/api_endpoints.dart` and replace the placeholder:

```dart
class ApiEndPoints {
  static const baseUrl = 'https://api.yourapp.com/v1/';
}
```

### Step 3 — Scaffold the Architecture

```bash
mason make flutter_architecture
```

### Step 4 — Initialize Your Own Git Repository

**macOS / Linux:**
```bash
git init
git add .
git commit -m "Initial commit from Flutter template"
git remote add origin https://github.com/yourusername/my_new_app.git
git branch -M main
git push -u origin main
```

**Windows (PowerShell):**
```powershell
git init
git add .
git commit -m "Initial commit from Flutter template"
git remote add origin https://github.com/yourusername/my_new_app.git
git branch -M main
git push -u origin main
```

---

## Project Structure

```
lib/
├── main.dart                        # Entry point — initializes AppBindings, runs GetMaterialApp
├── core/
│   ├── app_dependencies.dart        # AppBindings — global DI setup (Dio, Session, Theme)
│   ├── constants/
│   │   ├── api_endpoints.dart       # Base URL & endpoint constants
│   │   ├── app_conts.dart           # App-wide constants
│   │   ├── app_icons.dart           # Generated icon path constants
│   │   ├── app_images.dart          # Generated image path constants
│   │   └── constants_exports.dart   # Barrel export
│   ├── error/
│   │   └── failures.dart            # Sealed domain-level failure classes
│   ├── local_storage/
│   │   ├── storage.dart             # FlutterSecureStorage singleton + StorageKeys
│   │   └── local_storage_exports.dart
│   ├── networks/
│   │   ├── exceptions/
│   │   │   ├── app_exceptions.dart  # Custom exception classes
│   │   │   └── exception_mapper.dart # Exception → Failure mapping
│   │   ├── network_manager/
│   │   │   ├── auth_interceptor.dart # Dio interceptor — Bearer token + 401 handling
│   │   │   ├── dio_helper.dart      # Dio wrapper (GET/POST/PUT/PATCH/DELETE + multipart)
│   │   │   ├── injection_container.dart # getDio() factory
│   │   │   └── prints.dart          # Debug logging utilities
│   │   └── networks_exports.dart
│   ├── services/
│   │   ├── session_manager.dart     # SessionController — auth state & token management
│   │   ├── splash_services.dart     # SplashServices — startup auth check & routing
│   │   └── services_exports.dart
│   ├── shared/
│   │   ├── datasource/
│   │   │   └── base_datasource.dart # Base class for remote datasources
│   │   ├── domain/
│   │   │   ├── entities/
│   │   │   │   └── user_session.dart # UserSession entity (accessToken, refreshToken)
│   │   │   ├── repository/
│   │   │   │   └── base_repository.dart
│   │   │   └── usecase/
│   │   │       ├── base_usecase.dart
│   │   │       └── execute_usecase.dart
│   │   └── shared_exports.dart
│   ├── theme/
│   │   ├── colors.dart              # AppColors — full Material 3 palette
│   │   ├── theme.dart               # AppThemes — light & dark ThemeData
│   │   ├── theme_controller.dart    # ThemeController (GetX) — toggle + persist
│   │   ├── theme_utils.dart         # BuildContext extensions for colors & text styles
│   │   └── theme_exports.dart
│   ├── utils/
│   │   ├── apptoast_utils.dart      # Toast notifications
│   │   ├── currency_utils.dart      # Currency formatting
│   │   ├── date_utils.dart          # Date formatting
│   │   ├── extensions.dart          # General Dart/Flutter extensions
│   │   ├── file_picker.dart         # FilePickerController (GetX wrapper)
│   │   ├── math_utils.dart          # Math utilities
│   │   ├── type_conversion.dart     # Type conversion helpers
│   │   ├── usecase_executor.dart    # executeUseCase() — handles loading/error/success
│   │   ├── validators.dart          # Validation extensions + Validator class
│   │   ├── widget_utils.dart        # Widget building helpers
│   │   └── utils_exports.dart
│   └── widgets/
│       ├── app_logo.dart
│       ├── builders.dart
│       ├── custom_appbar.dart
│       ├── custom_button.dart
│       ├── custom_dropdown_textfield.dart
│       ├── custom_searchfield.dart
│       ├── custom_textfield.dart
│       ├── loading_indicator.dart
│       ├── loading_popup.dart
│       ├── state_widgets.dart
│       ├── ui_helpers.dart
│       ├── wrappers.dart
│       └── widgets_exports.dart
├── features/
│   ├── auth/
│   │   ├── data/
│   │   │   ├── datasources/         # Remote API calls via DioHelper
│   │   │   ├── models/
│   │   │   │   ├── request_models/  # Freezed request DTOs
│   │   │   │   └── response_models/ # Freezed response DTOs
│   │   │   └── repository_impl/     # Repository implementations
│   │   ├── domain/
│   │   │   ├── entities/            # Pure Dart entities
│   │   │   ├── repositories/        # Abstract repository interfaces
│   │   │   └── usecases/            # One class per use case
│   │   └── presentation/
│   │       └── signin/
│   │           ├── dependencies/    # GetX Binding (feature-scoped DI)
│   │           ├── viewmodels/      # GetxController — business logic + state
│   │           └── views/           # Screen widgets
│   └── splash/
│       └── splash_view.dart
└── routes/
    ├── route_names.dart             # RouteNames — string path constants
    ├── routes.dart                  # AppRoutes — GetPage list
    └── routes_exports.dart
```

Each feature follows this structure:
```
features/<feature>/
├── data/
│   ├── datasources/                 # Remote/local datasource implementations
│   ├── models/
│   │   ├── request_models/          # Freezed request DTOs
│   │   └── response_models/         # Freezed response DTOs
│   └── repository_impl/             # Repository implementations
├── domain/
│   ├── entities/                    # Pure Dart entities
│   ├── repositories/                # Abstract interfaces
│   └── usecases/                    # One class per use case
└── presentation/
    └── <screen>/
        ├── dependencies/            # GetX Binding (scoped DI)
        ├── viewmodels/              # GetxController
        └── views/                   # Screen widgets
```

---

## Dependency Injection

The template uses GetX's built-in DI — no separate package needed.

### Global dependencies (`AppBindings`)

Registered at startup in `lib/core/app_dependencies.dart`:

```dart
class AppBindings extends Bindings {
  @override
  Future<void> dependencies() async {
    Get.put<Dio>(getDio(), permanent: true);
    Get.put(DioHelper(Get.find()), permanent: true);
    Get.put(SessionController(), permanent: true);

    final themeController = Get.put(ThemeController(), permanent: true);
    await themeController.loadTheme();

    Get.lazyPut(() => FilePickerController(), fenix: true);
  }
}
```

### Feature-scoped dependencies (Bindings)

Each route declares a `Binding` that lazily registers its dependencies:

```dart
class SigninBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<IRemoteAuthDataSource>(() => AuthRemoteDataSourceImpl(Get.find()));
    Get.lazyPut<IAuthRepository>(() => AuthRepositoryImpl(Get.find()));
    Get.lazyPut<SigninUsecase>(() => SigninUsecase(Get.find()));
    Get.lazyPut<SigninViewModel>(() => SigninViewModel(Get.find()));
  }
}
```

Dependencies are created only when the screen is navigated to and disposed when the screen is popped.

---

## Routing

Routes are defined as a `List<GetPage>` in `lib/routes/routes.dart`:

```dart
class AppRoutes {
  static final List<GetPage> routes = [
    GetPage(
      name: RouteNames.splash,
      page: () => const SplashView(),
    ),
    GetPage(
      name: RouteNames.signin,
      page: () => const SigninView(),
      binding: SigninBinding(),
    ),
  ];

  static const String initialRoute = RouteNames.splash;
}
```

Navigate between screens:

```dart
Get.toNamed(RouteNames.signin);        // push
Get.offNamed(RouteNames.home);         // replace current
Get.offAllNamed(RouteNames.signin);    // clear stack
Get.back();                            // go back
```

To add a new route:
1. Add the path constant to `lib/routes/route_names.dart`
2. Add a `GetPage` entry to `lib/routes/routes.dart` with its `Binding`

### Route guards

`lib/core/middlewares/auth_middleware.dart` has two `GetMiddleware`s you
can attach to a `GetPage` to gate access — neither is wired up by
default:

```dart
// Requires a signed-in user; redirects to signin otherwise.
GetPage(
  name: RouteNames.home,
  page: () => const HomeView(),
  binding: HomeBinding(),
  middlewares: [AuthMiddleware()],
),

// Redirects an already-signed-in user away from a guest-only screen.
GetPage(
  name: RouteNames.signin,
  page: () => const SigninView(),
  binding: SigninBinding(),
  middlewares: [GuestMiddleware(redirectTo: RouteNames.home)],
),
```

---

## State Management (GetX ViewModels)

Feature ViewModels extend `GetxController`. Use `.obs` for reactive state:

```dart
class SigninViewModel extends GetxController {
  final SigninUsecase _signinUsecase;
  SigninViewModel(this._signinUsecase);

  final RxBool isLoading = false.obs;

  Future<void> signin(String email, String password) async {
    await executeUseCase(
      useCase: () => _signinUsecase(SigninParams(email, password)),
      onSuccess: (session) => Get.offAllNamed(RouteNames.home),
      loadingState: isLoading,
    );
  }
}
```

Access the ViewModel in a view:

```dart
// Auto-injected via Binding — just find it
final vm = Get.find<SigninViewModel>();
```

React to state with `Obx` (rebuilds only the wrapped widget):

```dart
Obx(() => vm.isLoading.value
  ? const LoadingIndicator()
  : CustomButton(text: 'Sign In', onPressed: vm.signin),
)
```

---

## Networking

`DioHelper` in `lib/core/networks/network_manager/dio_helper.dart` wraps all HTTP calls:

```dart
// GET
final response = await dioHelper.getApi(url: ApiEndPoints.loginByUid);

// POST with JSON body
final response = await dioHelper.postApi(
  url: ApiEndPoints.loginByUid,
  requestBody: loginRequest.toJson(),
);

// File upload
final response = await dioHelper.uploadSingleFile(
  url: ApiEndPoints.signupUser,
  filePath: '/path/to/file.jpg',
  fieldName: 'avatar',
);
```

The `AuthInterceptor` automatically:
- Attaches the Bearer token to every request header
- Intercepts 401 responses → clears session → redirects to sign-in

Error flow:
```
DioException → AppException → Failure (Either.left)
    → executeUseCase onError handler → Toast / ViewModel state
```

---

## `executeUseCase` Helper

`lib/core/utils/usecase_executor.dart` removes the loading/error boilerplate from every ViewModel:

```dart
await executeUseCase<UserSession>(
  useCase: () => _signinUsecase(params),
  onSuccess: (session) {
    // handle success
  },
  onError: (failure) {
    // optional custom error handling
  },
  loadingState: isLoading,   // RxBool — toggled automatically
  showError: true,           // shows toast on failure (default: true)
);
```

---

## Theme

`ThemeController` persists the theme mode to secure storage and exposes a reactive `themeMode`:

```dart
ThemeController.to.toggleTheme();       // toggle light/dark
ThemeController.to.setTheme(isDark: true); // set explicitly
ThemeController.to.isDarkMode.value     // read current state
```

Theme-aware colors and text styles via `BuildContext` extensions (`lib/core/theme/theme_utils.dart`):

```dart
context.primary        // brand color
context.surface        // card/sheet background (light/dark aware)
context.textPrimary    // main text color
context.isDark         // bool
context.bodyMedium     // TextStyle — never hardcode fontSize
context.titleLarge     // TextStyle
```

---

## Custom Widgets

Never use raw Material widgets directly in feature views:

| Use | Instead of |
|-----|-----------|
| `CustomButton(text:, onPressed:, isLoading:)` | `ElevatedButton` |
| `CustomTextField(label:, controller:, validator:)` | `TextFormField` |
| `CustomAppBar(title:)` | `AppBar` |
| `LoadingIndicator()` | `CircularProgressIndicator` |
| `LoadingPopup()` | raw `showDialog` spinner |
| `CustomDropdown(...)` | `DropdownButtonFormField` |
| `CustomSearchField(...)` | raw `TextField` |

---

## Mason Code Generation

Mason bricks generate boilerplate so you write only business logic.

```bash
# Scaffold a full clean-arch feature (data + domain + presentation + binding)
mason make create_feature

# Add a new screen to an existing feature
mason make add_screen

# Generate project folder structure from scratch
mason make flutter_architecture

# Generate asset constant classes from assets/ folder
mason make asset_generator
```

---

## Code Generation (Freezed / JSON)

Run after creating or editing any `@freezed` model:

```bash
# Single build
dart run build_runner build --delete-conflicting-outputs

# Watch mode (auto-rebuilds on save)
dart run build_runner watch --delete-conflicting-outputs
```

---

## Running & Building

```bash
# Run in debug mode
flutter run

# List connected devices
flutter devices

# Run on a specific device
flutter run -d <device_id>

# Build release APK (Android)
flutter build apk --release

# Build App Bundle (Play Store)
flutter build appbundle --release

# Build iOS — macOS only, requires Xcode
flutter build ios --release

# Build for Web
flutter build web --release

# Build for Windows desktop — Windows only
flutter build windows --release
```

---

## Running Tests

```bash
# Run all tests
flutter test

# Run a specific test file
flutter test test/widget_test.dart

# Run with coverage
flutter test --coverage

# View coverage report (macOS/Linux)
genhtml coverage/lcov.info -o coverage/html && open coverage/html/index.html

# View coverage report (Windows PowerShell)
genhtml coverage/lcov.info -o coverage/html; start coverage/html/index.html
```

---

## Linting & Formatting

```bash
# Analyze code
flutter analyze

# Format all Dart files
dart format lib/ --line-length 100

# Fix auto-fixable lint issues
dart fix --apply
```

---

## Environment Configuration

By default, the API base URL is a single hardcoded constant in
`lib/core/constants/api_endpoints.dart` — there's no `--dart-define`
wiring out of the box. If you want per-environment URLs (dev/staging/
prod), wire it up yourself:

1. In `api_endpoints.dart`, change `baseUrl` to read from the
   environment:
   ```dart
   class ApiEndPoints {
     static const baseUrl = String.fromEnvironment(
       'BASE_URL',
       defaultValue: 'https://api.example.com/v1/',
     );
     static const String loginByUid = "${baseUrl}user/signinUid";
   }
   ```
2. Pass the value at build/run time:

   **macOS / Linux:**
   ```bash
   flutter run --dart-define=BASE_URL=https://staging.api.yourapp.com/v1/
   ```

   **Windows (PowerShell):**
   ```powershell
   flutter run --dart-define=BASE_URL=https://staging.api.yourapp.com/v1/
   ```

---

## Architecture Overview

```
Presentation (GetxController / GetPage / Views)
        |
        | calls usecases via executeUseCase()
        v
Domain (Entities / Repository interfaces / Usecases → Either<Failure, T>)
        |
        | implemented by
        v
Data (Datasources / Freezed Models / Repository Implementations / Dio)

Core (GetX DI / Theme / Utils / Widgets) — shared by all layers
```

Error flow:
```
DioException → AppException → Failure (Either.left)
    → executeUseCase onError → Toast / ViewModel state
```

---

## Key Packages

| Package | Purpose |
|---------|---------|
| `get` | State management, DI, navigation |
| `dio` | HTTP client |
| `freezed` | Immutable models + unions |
| `fpdart` | Either / functional patterns |
| `flutter_secure_storage` | Encrypted token & preference storage |
| `google_fonts` | Typography |
| `cached_network_image` | Image caching |
| `another_flushbar` | Toast / snackbar notifications |
| `image_picker` | Camera & gallery access |
| `file_picker` | Document & file selection |
| `intl` | Date & number formatting |
| `mason` | Code generation bricks |

---

## Troubleshooting

### `flutter pub get` fails
Confirm Flutter SDK is on `PATH`: `flutter --version`. On Windows, restart PowerShell after adding Flutter to PATH.

### Build runner errors
```bash
dart run build_runner clean
dart run build_runner build --delete-conflicting-outputs
```

### Mason bricks not found
```bash
mason get
```

### iOS build fails (macOS only)
```bash
cd ios && pod install && cd ..
flutter clean && flutter run
```

### "Unable to locate Android SDK"
Set `ANDROID_HOME` in your shell profile (`~/.zshrc`, `~/.bashrc`) or Windows Environment Variables.

### Windows: `rm -rf` not recognized
Use PowerShell: `Remove-Item -Recurse -Force <path>`

---

## Recommended Next Steps

After cloning and renaming:

- [ ] Set API base URL in `lib/core/constants/api_endpoints.dart`
- [ ] Replace `assets/icons/logo.png` with your app logo
- [ ] Update brand colors in `lib/core/theme/colors.dart`
- [ ] Add features with `mason make create_feature` or screens with `mason make add_screen`
- [ ] Run `mason make asset_generator` after adding new assets
- [ ] Write unit tests for each use case and ViewModel
- [ ] Set up CI/CD (GitHub Actions recommended)
- [ ] Configure Firebase (Analytics + Crashlytics) for release builds
- [ ] Add localization if targeting multiple languages

---

## Contributing

1. Fork the repository
2. Create a feature branch: `git checkout -b feat/your-feature`
3. Commit with a descriptive message
4. Open a Pull Request

Please follow the existing architecture conventions. See [CLAUDE.md](CLAUDE.md) for detailed development guidelines.

---

## License

MIT — use freely in personal and commercial projects.
