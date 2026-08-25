# CLAUDE.md

Persistent context for AI agents working in this repo. Read this before
exploring the codebase from scratch — it saves re-deriving conventions
that aren't obvious from the code alone. This is the `clean_mvvm_getx`
branch — a sibling `clean_mvvm_provider` branch exists using a different
stack (Provider + a custom `Result<T>` type instead of GetX + `Either`);
don't assume anything from one applies to the other without checking.

## What this project is

A Flutter Clean Architecture + GetX + fpdart starter template. It is not
itself an app — `lib/features/auth` (screen: `signin`) is the one
concrete example feature, everything else gets scaffolded per-project via
Mason bricks (see below). If you're asked to "add a feature" or "add a
screen," check first whether a brick already does it — don't hand-write
what a brick would generate.

## Architecture rules

Every feature under `lib/features/<name>/` follows the same layering:

```
data/
  datasources/           — talks to DioHelper (REST) or another SDK
  models/                 request_models/ + response_models/ (freezed)
  repository_impl/       — maps models -> domain success type, extends BaseRepository
domain/
  entities/               (often unused in practice — see gotcha below)
  repositories/           abstract interface (I<Feature>Repository)
  usecases/               implements Usecase<SuccessType, Params>, calls the repository
presentation/
  <screen>/               one folder per screen (e.g. signin)
    views/                GetView<ViewModel>
    viewmodels/           extends GetxController
    dependencies/         <Screen>Binding extends Bindings
    widgets/
<feature>_exports.dart   — barrel export; the ONLY way other
                            features/core files should import this feature
```

**Never let a REST/SDK-specific type escape the repository boundary.**
`data/repository_impl/*.dart` maps the raw response model to the domain
success type. Domain and presentation never see the response model or a
`DioException`/`FirebaseAuthException` directly.

**Error handling**: everything funnels through `Either<Failure, T>`
(fpdart), not the custom `Result<T>` type the `clean_mvvm_provider`
branch uses. `BaseRepository.execute()`
(`lib/core/shared/domain/repository/base_repository.dart`) catches
whatever the datasource throws and maps it: `AppException -> e.toFailure()`
(via `lib/core/networks/exceptions/exception_mapper.dart`), anything else
`-> UnknownFailure(e.toString())`.

`Failure` (`lib/core/error/failures.dart`) is a sealed class with 10
`final class` subtypes: `NetworkFailure`, `TimeoutFailure`,
`ServerFailure` (carries `statusCode`), `UnauthorizedFailure`,
`ForbiddenFailure`, `NotFoundFailure`, `ValidationFailure`,
`RateLimitFailure`, `CacheFailure` (currently unused — nothing throws a
cache-related `AppException` yet), `UnknownFailure`.

`UnknownFailure.message` is always the fixed, user-safe string "An
unexpected error occurred. Please try again." — never the raw
`e.toString()`. The raw exception text is only available on
`UnknownFailure.debugMessage`, for logs, never for display. This is
deliberate: `executeUseCase` shows `failure.message` directly in a toast
by default, so anything put in `Failure.message` is user-facing. When
adding a new `Failure` subtype or exception mapping, only put
server/validation text a user should see in `message` — route anything
that could contain stack internals or plugin error text through a
debug-only field instead, the same way `UnknownFailure` does.

**Global error handling** (`lib/main.dart`): `main()` wraps everything in
`runZonedGuarded`, sets `FlutterError.onError` (framework build/layout/
paint errors) and `PlatformDispatcher.instance.onError` (everything
else, e.g. an un-awaited `Future` that throws), and — release builds
only — replaces `ErrorWidget.builder` with a generic "Something went
wrong" widget instead of the default red error screen. All three funnel
into one `_reportError()` function in `main.dart`, which currently just
`debugPrint`s in debug builds. That's the single place to wire in a
crash reporter (Crashlytics, Sentry, ...) later — don't scatter error
reporting calls elsewhere.

`executeUseCase` (`lib/core/utils/usecase_executor.dart`, re-exported via
`execute_usecase.dart`) is what ViewModels call — not a mixin like the
provider branch's `UseCaseExecutor`, a plain top-level function:
```dart
Future<void> executeUseCase<T>({
  required Future<Either<Failure, T>> Function() useCase,
  required Function(T data) onSuccess,
  Function(Failure error)? onError,
  RxBool? loadingState,   // nullable — auto-toggled true/false if provided
  bool showError = true,  // auto-shows an error toast via AppToastsUtils unless false
}) async
```
It returns `Future<void>` — the result is delivered via the `onSuccess`/
`onError` callbacks, not as a return value.

## Reuse before you build — this template is not a blank slate

This repo ships a large, working set of extensions/utils/widgets. Before
writing a helper method, formatter, validator, or common widget, check
whether one already exists. `lib/core/utils/utils_exports.dart` and
`lib/core/widgets/widgets_exports.dart` are the barrels.

#### `lib/core/utils/`

- **`extensions.dart`** — `ContextExtensions` on `BuildContext`:
  `screenWidth`, `screenHeight`, `paddingTop/Bottom`, `pixelRatio`,
  `platformBrightness`, `isLandscape`/`isPortrait`, `locale`,
  `navigator`, `bouncingScrollPhysics`/`neverScrollableScrollPhysics`,
  `scaffold`, `overlay`, `focusScope`, `formState`, `scrollController`.
  `StringExtensions` — validation getters (see `validators.dart` below).
- **`date_utils.dart`** — `DateTimeExtensions` on `DateTime`: date checks
  (`isToday/isYesterday/isTomorrow/isPast/isFuture`,
  `isSameDay/Month/Year`, `isThisWeek/Month/Year`), weekday
  (`isWeekend/isWeekday`, `dayName`, `shortDayName`, `monthName`,
  `shortMonthName`), formatting (`formatDate/formatISODate/formatDateTime`,
  `formatted`, `formattedLong`, `timeOnly`, `time12Hour`, `fullFormat`,
  `format(pattern)`), relative time (`timeAgo`, `timeAgoShort`,
  `timeUntil`), age/diff (`getAge()`,
  `differenceInDays/Months/Years/Hours/Minutes`), arithmetic
  (`addDays/subtractDays`, `addMonths/subtractMonths`,
  `addYears/subtractYears`, `addHours`, `addMinutes`), period bounds
  (`startOfDay/endOfDay`, `startOfWeek/endOfWeek`,
  `startOfMonth/endOfMonth`, `startOfYear/endOfYear`,
  `startOfQuarter/endOfQuarter`), week/month/quarter info (`weekOfYear`,
  `firstDayOfWeek/lastDayOfWeek`, `daysInMonth`,
  `firstDayOfMonth/lastDayOfMonth`, `isLeapYear`, `quarter`), business
  days (`nextBusinessDay`, `previousBusinessDay`, `addBusinessDays(n)`,
  `businessDaysBetween`), `copyWith(...)`. Plus
  `NullableDateTimeExtensions` (`orNow`, `orDefault`, `formatOrEmpty`,
  `timeAgoOrEmpty`, `isNullOrPast`, `isNullOrFuture`),
  `StringToDateTime` (`toDateTime`, `parseDate`, `parseCommonDate`,
  `isValidDate`), `DurationExtensions` (`formatted`, `formattedShort`,
  `readable`), `IntToDuration` (`.days`/`.hours`/`.minutes`/`.seconds`/
  `.milliseconds`), `DurationFormatting` on `num`
  (`asMinutesSeconds`, `asDuration`, `asMilliseconds`).
- **`math_utils.dart`** — `PercentageFormatting` (`asPercentage`,
  `toPercentage`, `asPercentageWithSign`), `DecimalFormatting`
  (`toDecimal`, `rounded`, `roundedUp`, `roundedDown`, `to2Decimals`,
  `to0Decimals`, `withoutTrailingZeros`), `FileSizeFormatting`
  (`asFileSize`, `toFileSize`), `OrdinalFormatting` on `int`
  (`asPosition`), `NumberValidation` (`isBetween`, `isPositive`,
  `isNegative`, `isZero`, `isEven`, `isOdd`, `clampValue`),
  `NullableNumberExtensions` on `num?` (`orZero`, `orDefault`,
  `asCurrencyOrEmpty`, `withCommasOrEmpty`, `isNullOrZero`).
- **`currency_utils.dart`** — `CurrencyFormatting` on `num`
  (`withCommas`, `asCurrency`, `formatCurrency`, `asPrice`,
  `formatPrice`, `asCompactCurrency`, `asPKR`, `asEUR`, `asGBP`,
  `asCompact`, `asCompactWithDecimals`, `toCompact`, `asSocialCount`),
  `StringToNumber` (`toIntOrNull`, `toDoubleOrNull`, `toIntOr`,
  `toDoubleOr`, `parseNumber`, `parseCurrency`).
- **`validators.dart`** — `StringValidationExtensions`: `isValidEmail`,
  `isValidPhone`, `isValidPakistaniPhone`, `isValidUSPhone`,
  `isValidPassword`, `isStrongPassword`, `isMediumPassword`,
  `passwordStrength`, `isValidName`, `isValidFullName`,
  `isValidUsername`, `isNumeric`, `isInteger`, `isAlpha`,
  `isAlphanumeric`, `isValidURL`, `isValidDomain`, `isValidIP`,
  `isValidCNIC`, `isValidPakistaniPassport`, `isValidCreditCard`,
  `isValidDate`, `isValidTime`, `isValidHexColor`, `isValidPostalCode`,
  `isValidISBN`, `isBlank`, `isNotBlank`, `isWhitespace`, `isLowerCase`,
  `isUpperCase`, `containsEmoji`, `isPalindrome`. Plus the `Validator`
  class (static, all return `String?` — use directly as a
  `CustomTextFormField`'s `validator:`): `validateRequired`,
  `validateEmail`, `validatePhone`, `validatePakistaniPhone`,
  `validatePassword`, `validateStrongPassword`, `validatePasswordMatch`,
  `validateName`, `validateFullName`, `validateUsername`,
  `validateMinLength`, `validateMaxLength`, `validateLengthRange`,
  `validateExactLength`, `validateNumeric`, `validateInteger`,
  `validateNumberRange`, `validateMinValue`, `validateMaxValue`,
  `validateURL`, `validateDomain`, `validateIP`, `validateCNIC`,
  `validateCreditCard`, `validateDate`, `validateAge`,
  `validateFutureDate`, `validatePastDate`, `validateRegex`,
  `validateMultiple`, `combineAnd(...)`. Also exports
  `PasswordStrengthIndicator`, a ready widget.
- **`widget_utils.dart`** — `WidgetExtensions` on `Widget`, chain
  directly instead of wrapping by hand: `withPadding`, `withMargin`,
  `showIf`, `onTap`, `center`, `withBorder`, `withBackground`,
  `withTooltip`, `withSize`, `expanded`, `flexible`, `withHero`,
  `withRotation`, `withScale`, `withTranslation`, `withFadeAnimation`,
  `withOpacity`, `align`, `withShadow`, `withRoundedCorners`,
  `onLongPress`, `onDoubleTap`, `withInkWell`, `positioned`,
  `withAspectRatio`, `constrained`, `fitted`, `clipOval`, `asCard`,
  `safeArea`, `scrollable`, `visible`, `decorated`, `withGradient`,
  `intrinsicHeight`, `intrinsicWidth`, `absorbPointer`, `ignorePointer`,
  `withSlideAnimation`, `withScaleAnimation`, `withRotationAnimation`,
  `container`, `color`. **There is no `.paddingAll()` anywhere in this
  app's own source** — use `.withPadding(const EdgeInsets.all(16))`
  instead (see gotcha below; `.paddingAll()` compiles anyway because it's
  a `package:get` extension, not this app's — a genuinely confusing thing
  to hit the first time, since the hand-written `signin_view.dart` and,
  until this session, `add_screen`/`create_feature`/`flutter_architecture`'s
  generated templates all called it).
- **`apptoast_utils.dart`** — `AppToastsUtils` (static; already what
  `executeUseCase` calls on failure — don't add a second toast
  mechanism): `show`, `showSuccess/showError/showWarning/showInfo`,
  positioned shortcuts `showSuccessTop/showErrorTop/...`/`...Bottom`.
- **`file_picker.dart`** — `FilePickerController extends GetxController`,
  registered globally in `AppBindings` (`fenix: true`).
- **`type_conversion.dart`** — worth skimming before writing type-coercion
  helpers by hand.

#### `lib/core/widgets/` (barrel: `widgets_exports.dart` -> `widgets.dart`)

`CustomButton`, `CustomTextFormField`, `CustomDropdownTextField`,
`CustomSearchField`, `CustomAppBar`, `AppLogo`, `LoadingIndicator`,
`LoadingPopup` — plus, split across a few files: `wrappers.dart`
(`UnfocusWrapper`, `KeyboardDismisser`, `ConditionalWrapper`,
`SafeAreaWrapper`, `PaddingWrapper`), `state_widgets.dart`
(`LoadingOverlay`, `EmptyStateWidget`, `ErrorStateWidget`,
`ShimmerLoading`), `ui_helpers.dart` (`DebouncedTextField`,
`DividerWithText`, `CardWrapper`, `ScrollToHide`, `PullToRefreshWrapper`,
`StatusBarColor`, `GradientContainer`, `PlaceholderBox`),
`builders.dart` (`AsyncBuilder<T>`, `StreamBuilderWrapper<T>`,
`ResponsiveBuilder`, `AnimatedVisibility`). Use these for any new screen
instead of raw `ElevatedButton`/`TextField`/`AppBar`.

If something genuinely doesn't exist yet, add it to the right existing
file rather than creating a new similarly-named file next to it.

## Dart style

Prefer modern Dart 3 shorthand where it matches this codebase's idiom:
pattern matching/switch expressions (see `AppExceptionToFailure.toFailure()`
in `exception_mapper.dart` for the style already used —
`switch (this) { NoInternetException e => NetworkFailure(e.message), ... }`),
records for multi-value returns, null-aware operators, collection
`if`/`for`, cascades, `const` constructors, arrow syntax for
single-expression functions. Don't force these where a plain `if`/loop
reads more clearly.

### Dot-shorthand syntax

This SDK (`^3.10.0`) supports Dart's dot-shorthand syntax — when a
parameter/variable/return/equality-check type is statically known, drop
the type name and write just `.member` (`EdgeInsets.all(12)` ->
`.all(12)`, `MainAxisAlignment.center` -> `.center`, `Curves.easeInOut`
-> `.easeInOut`, `ScrollController()` -> `.new()`, `int.parse('8')` ->
`.parse('8')`). Works for enum values, static getters/constants, named
and unnamed constructors, and static methods — anywhere the compiler can
pin a concrete type (typed params/variables/returns, `const` contexts,
typed collection literals, the right-hand side of `==`). Does **not**
work as the start of an expression statement, on the left-hand side of
`==`, after a type-obscuring cast, or anywhere the target type is
`dynamic`/ambiguous. Sources:
[Dart language: dot shorthands](https://dart.dev/language/dot-shorthands),
[Dot shorthands in Flutter](https://docs.flutter.dev/ui/dot-shorthands).

## The wiring convention — no markers, just anchored text splicing

**This branch has no `// GENERATED_..._START/END` marker comments
anywhere** (unlike `clean_mvvm_provider`, which does). Wiring a new
screen/feature into `route_names.dart`/`routes.dart` is done by every
brick's hook directly:

- `route_names.dart`: find `content.lastIndexOf('}')` (the closing brace
  of the `RouteNames` class), insert `  static const String x = '/x';`
  just before it.
- `routes.dart`: regex-match `static\s+final\s+List<GetPage>\s+routes\s*=\s*\[`,
  then walk bracket depth (`[`/`]`) from there to find the list's
  matching `]`, and splice a new `GetPage(...)` entry in before it.
  Imports are added by finding the last `^import '.*';` line and
  inserting after it.
- Both directions guard against duplicates via a literal substring check
  (`content.contains("String $fileName")` /
  `content.contains('${className}View()')`) — not an idempotent marker,
  just a plain string check.
- **`routes.dart` imports each screen's view + binding directly**
  (`import '../features/x/presentation/y/views/y_view.dart';` +
  `.../dependencies/y_binding.dart';`) — there is no
  barrel-import-for-routing convention here.
- **`AppBindings`** (`lib/core/app_dependencies.dart`) only holds truly
  global singletons (`Dio`, `DioHelper`, `SessionController`,
  `ThemeController`, `FilePickerController`) and historically was never
  touched by any brick — `add_firebase` is the first exception, since
  Firebase Auth infra is genuinely global/app-wide, same category as
  what's already there.

### Route guards ("guard zones")

`lib/core/middlewares/auth_middleware.dart` provides two `GetMiddleware`
classes for protecting/gatekeeping routes — neither is attached to any
`GetPage` by default:

- **`AuthMiddleware`** — redirects to `RouteNames.signin` if
  `SessionController.instance.isLoggedIn` is false. Attach to any route
  that requires a signed-in user: `GetPage(..., middlewares:
  [AuthMiddleware()])`.
- **`GuestMiddleware`** — the inverse; redirects an already-logged-in
  user away from a guest-only route (signin/signup) to a
  `redirectTo` route you supply. **Not wired onto `signin`/`signup`
  today** because there is no authenticated landing route yet to send
  users to (see the TODO in `SplashServices.checkLoginStatus()`,
  `lib/core/services/splash_services.dart`) — attaching it with nowhere
  valid to redirect to would risk a redirect loop with splash. Wire it
  up once you add a real home/dashboard route:
  `GetPage(..., middlewares: [GuestMiddleware(redirectTo: RouteNames.home)])`.

Before this, the only auth check in the whole app was the one-time
`SplashServices.checkLoginStatus()` run at launch — nothing re-checked
auth state on direct/deep-link navigation to a route added later. Any
new protected screen (via `create_feature`/`add_page`) should get
`AuthMiddleware` attached explicitly; the bricks do not do this for you
automatically, since they can't know which screens should be protected.

**Any new brick must follow this same anchored-splice approach** (find a
known-stable literal line/pattern, insert relative to it, fail loudly if
not found) — do not assume markers exist, and do not blindly overwrite a
file that might already have content (see the `flutter_architecture`
gotcha below).

## Bricks — what each one does

All defined in `mason.yaml`, source in `bricks/`. Run `mason get` once
per clone (or after editing any brick, or after `mason.yaml` changes)
before `mason make`. `add_page` (originally named `add_screen`, renamed
for consistency — see gotcha below) existed in `bricks/` but was **not
registered in `mason.yaml`** until an earlier session — if a brick
directory exists but `mason make <name>` says it's not found, check
`mason.yaml` first.

| Brick | Use when | Vars |
|---|---|---|
| `flutter_architecture` | Bootstrapping this template's structure + the `signin` example feature into a brand-new/empty project. Refuses to run if `lib/features` already has a feature (fixed this session — it used to unconditionally overwrite `route_names.dart`/`routes.dart`). | none |
| `create_feature` | Adding a brand-new feature module (own data/domain/presentation). | `page_name` (feature name, despite the var name) |
| `add_page` | Adding another screen to a feature that already exists. | `feature_name`, `screen_name` |
| `remove_page` | Deleting one screen and its `route_names.dart`/`routes.dart`/barrel-export wiring. Inverse of `add_page`. | `feature_name`, `screen_name`, `confirm` |
| `remove_feature` | Deleting an entire feature module — discovers every screen under `presentation/*/` (not just the feature's original one) and removes each one's wiring before deleting the directory. Inverse of `create_feature`. | `feature_name`, `confirm` |
| `add_firebase` | Adding Firebase Auth as a **drop-in alternative** to REST auth — implements the same `IAuthRepository` interface, maps to the same `UserSession` domain type. Does **not** activate itself (see below). | `confirm` |
| `remove_firebase` | Undoing `add_firebase`. Refuses to run if Firebase is currently the active `IAuthRepository`. | `confirm` |
| `asset_generator` | Regenerating asset path constants after adding files under `assets/`. | `project_name` |

**`add_firebase` never flips `IAuthRepository` to
`FirebaseAuthRepositoryImpl` itself** — that's a deliberate one-line
manual edit in `lib/features/auth/presentation/signin/dependencies/signin_binding.dart`,
documented in the brick's own console output. Never make a brick change
which backend is *active* without the user asking for that specific
switch.

**Boolean vars need `=` on the CLI**: `--confirm=true`, not bare
`--confirm` (errors with "Missing argument"). Interactive runs (no
flags) prompt y/N instead.

**Removal bricks scan `lib/` for external references before deleting**,
and warn about anything outside brick-generated files that still points
at what's being removed (e.g. removing `auth` warns that
`lib/core/services/session_manager.dart` depends on `UserSession`/the
auth feature). This is a *warning*, not a block — `confirm` is the
actual gate. When writing a new removal brick, exclude from that scan
whatever files the brick's own `post_gen.dart` already auto-fixes —
otherwise the warning is just noise about work that's about to happen
anyway (a real bug this session hit and fixed).

## Known gotchas

- **`.paddingAll()` does exist, but don't use it.** It's not from this
  app's own code — it's `package:get`'s own `Widget` extension
  (`get_utils/src/extensions/widget_extensions.dart`), silently in scope
  anywhere `package:get/get.dart` is imported or re-exported (every
  `_exports.dart` barrel `create_feature`/`flutter_architecture` generate
  does `export 'package:get/get.dart';`). That's why `signin_view.dart`
  and `create_feature`'s generated views compiled fine while calling it —
  a genuinely confusing thing to debug the first time you hit it, since
  there is no `.paddingAll()` anywhere in this app's own source. This
  codebase standardizes on `.withPadding(const EdgeInsets.all(16))`
  (from `WidgetExtensions`, `widget_utils.dart`) instead, since it takes
  arbitrary `EdgeInsets` (not just uniform padding) and doesn't leave a
  reader wondering which package a call came from. Use `.withPadding()`
  in any new code — all brick templates and the hand-written `signin`/
  `signup` views were fixed to do this.
- **`add_screen`/`remove_screen` were renamed to `add_page`/`remove_page`**
  for consistency with `create_feature`'s own `page_name` var and with
  the sibling `clean_mvvm_provider` branch's naming. Only the brick
  identity (directory, `brick.yaml` name, `mason.yaml` key, and
  user-facing console/prompt text) changed — the `feature_name`/
  `screen_name` vars and internal identifiers (`screenFileName`, etc.)
  were left as-is, since renaming those has no functional value and
  would have meant touching far more of each hook for no real benefit.
- **Each screen's `Bindings` independently registers its own
  dependencies**, tied to its own `GetPage`. A feature with multiple
  screens (e.g. a shared `DataSource`/`Repository` used by more than
  one) only has those shared dependencies registered once the screen
  that first `Get.lazyPut`s them has actually had its binding run — i.e.
  whichever screen's route the user navigated to first. This is an
  existing characteristic of this branch's DI lifecycle, not something
  the add/remove bricks change or something to "fix" incidentally while
  touching nearby code.
- **`route_paths.dart` is vestigial** — just `export 'route_names.dart';`
  for backward compatibility. Use `RouteNames` directly; don't write a
  `RoutePaths` class (an old version of `flutter_architecture` did this
  and was fixed this session).
- **`domain/entities/`** often ends up unused in practice — e.g.
  `SigninEntity` is dead code; the real domain success type flowing
  through `IAuthRepository`/`UserSession` is
  `lib/core/shared/domain/entities/user_session.dart`
  (`accessToken`/`refreshToken`/`tokenType` — no id/name/email). Check
  what a usecase/repository actually returns before assuming the
  `entities/` file is the real domain type.
- **`LocalStorage.setValues()` wiping all of secure storage (including
  the active session) on a `PlatformException` is deliberate, not a
  bug.** On Android, that exception almost always means the
  Keystore-encrypted master key is corrupted (a known OS-level issue
  after a backup restore, OS upgrade, or lock-screen/biometric reset) —
  deleting only the failing key doesn't fix it since the corruption is
  in the shared master key, not per-entry, so a full reset is the
  documented recovery. `TimeoutException`/other errors are treated as
  transient and do NOT wipe storage. Don't "fix" this into a
  per-key-only delete without understanding this — see the doc comment
  above `setValues()` in `lib/core/local_storage/storage.dart`.

## Verification workflow — do not skip this

**Never run `mason make`/`build_runner`/`flutter pub get` directly
against this repo's own tracked working tree when developing or testing
a brick.** Copy the repo to a scratch temp directory first, run the
brick there, verify, then discard the copy.

```sh
robocopy "D:\path\to\this\repo" "C:\path\to\scratch\dir" //E //XD .git build .dart_tool //XF *.dill
```

Use `//E` (double slash) on Windows/Git Bash — a single `/E` gets
mangled by MSYS path conversion into `E:/`. Verify the destination path
landed correctly before trusting the copy.

After copying, **always** `rm -rf .mason mason-lock.json && mason get`
in the scratch copy before running anything there — a copied
`.mason/bricks.json` still points at this repo's own absolute paths
(this repo's `.mason/bricks.json` has been found pointing at a stale
`C:/Users/User/Flutter-Template/...` path from a different clone
location before — always regenerate rather than trust it). A brick that
isn't found, or a var that mysteriously doesn't exist, is almost always
this stale-cache problem, not a bug in the brick.

Round-trip test any add/remove brick pair by running both in the same
scratch copy and diffing the touched files against their pre-`add_*`
state — they should be identical except for incidental blank-line
differences from `dart format`. If they're not, something in the removal
regex/splicing logic is wrong.

After verifying in scratch, run `flutter analyze --fatal-infos` and
`flutter test` in the real repo as a final sanity check — this project's
own hook `.dart` files (e.g. `bricks/create_feature/hooks/post_gen.dart`)
are **not** excluded from analysis (only `bricks/**/__brick__/**` is), so
a bug in a hook script shows up in `flutter analyze` same as any other
Dart file.

## Line endings

Files in this repo are CRLF (Windows/git `autocrlf`). Any brick hook
that does plain string/regex matching against existing file content
needs to normalize CRLF -> LF before matching and convert back before
writing, or the match silently fails against real files. See the
`_RawFile` helper class in `add_firebase`/`remove_page`/
`remove_feature`/`remove_firebase`'s `hooks/post_gen.dart`.

## Mason build cache

`bricks/*/hooks/build/hooks/{pre_gen,post_gen}/*.dill` and
`bricks/*/hooks/pubspec.lock` are committed — compiled hook caches that
speed up `mason make`. Re-commit them after editing a hook's `.dart`
source (the hash in the filename changes). `.mason/bricks.json` also
needs a refresh (`rm -rf .mason mason-lock.json && mason get`) after
renaming/adding/removing a brick or registering one in `mason.yaml` for
the first time.
