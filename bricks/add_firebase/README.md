# add_firebase

Adds Firebase Authentication as a **drop-in alternative** to this
template's REST-backed auth — not a replacement, and not wired in as the
active implementation by default.

## Why this works cleanly

This template's `IAuthRepository` contract (`signinUserById`, taking a
`LoginUserById` and returning `Either<Failure, UserSession>`) is already
backend-agnostic: `UserSession` has no REST-specific shape (just
`accessToken`/`refreshToken`/`tokenType`), and `LoginUserById` only
carries `uid`/`password`. So this brick implements the *same*
`IAuthRepository` interface against Firebase instead of Dio, and nothing
above the repository boundary (the usecase, viewmodel, view,
`SessionController`) needs to change either way.

## What it generates

```
lib/core/networks/
  exceptions/firebase_auth_exceptions.dart   (FirebaseAuthException -> AppException mapping)
  firebase/firebase_auth_helper.dart         (Firebase-Auth counterpart to DioHelper)

lib/features/auth/data/repository_impl/
  firebase_auth_repository_impl.dart         (implements IAuthRepository)
```

...and wires it up:

- `pubspec.yaml` — adds `firebase_core`/`firebase_auth`.
- `android/settings.gradle.kts` / `android/app/build.gradle.kts` — adds
  the `google-services` Gradle plugin, applied **only if
  `google-services.json` exists**, so a fresh clone still builds before
  Firebase is actually configured.
- `lib/main.dart` — adds `await Firebase.initializeApp();` before
  `await AppBindings().dependencies();`.
- `lib/core/app_dependencies.dart` (`AppBindings.dependencies()`) —
  registers `FirebaseAuth` and `FirebaseAuthHelper` as global singletons
  (same category as the `Dio`/`SessionController` already registered
  there), but does **not** change the active `IAuthRepository`
  registration.
- `lib/features/auth/auth_exports.dart` — exports the new repository
  impl.

## Exception handling

`FirebaseAuthHelper` never lets a raw `FirebaseAuthException` (or any
other exception) escape — every method catches it and throws this app's
own `AppException` vocabulary instead (`UserNotFoundAuthException`,
`WrongPasswordAuthException`, `EmailAlreadyInUseAuthException`,
`WeakPasswordAuthException`, `TooManyRequestsAuthException`,
`NetworkRequestFailedAuthException`, etc.). `FirebaseAuthRepositoryImpl`
then runs every call through the same `BaseRepository.execute()` every
REST repository already uses, so Firebase errors flow through the exact
same `Either<Failure, T>` -> `executeUseCase` -> UI error-toast pipeline
as REST errors.

## What you still have to do yourself

1. Run `flutterfire configure`, or manually add
   `android/app/google-services.json` and
   `ios/Runner/GoogleService-Info.plist` from your Firebase console
   project.
2. In the Firebase console, enable the **Email/Password** sign-in
   provider under Authentication -> Sign-in method.
3. Run `flutter pub get`.
4. Switch auth over to Firebase by editing
   `lib/features/auth/presentation/signin/dependencies/signin_binding.dart`:
   ```dart
   // before:
   Get.lazyPut<IAuthRepository>(
     () => AuthRepositoryImpl(dataSource: Get.find()),
   );
   // after:
   Get.lazyPut<IAuthRepository>(
     () => FirebaseAuthRepositoryImpl(firebaseAuthHelper: Get.find()),
   );
   ```
   This is a deliberate one-line, manual step — running this brick never
   silently changes which backend your app's auth actually uses.

## Usage

```sh
mason make add_firebase --confirm
```
