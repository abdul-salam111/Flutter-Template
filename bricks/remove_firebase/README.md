# remove_firebase

The inverse of `add_firebase` — permanently deletes the Firebase Auth
infrastructure it added and reverts every file it wired:

```
lib/core/networks/firebase/                                                (deleted)
lib/core/networks/exceptions/firebase_auth_exceptions.dart                 (deleted)
lib/features/auth/data/repository_impl/firebase_auth_repository_impl.dart  (deleted)

pubspec.yaml                          (firebase_core/firebase_auth removed)
android/settings.gradle.kts           (google-services plugin declaration removed)
android/app/build.gradle.kts          (conditional google-services apply removed)
lib/main.dart                         (Firebase.initializeApp() call + import removed)
lib/core/app_dependencies.dart        (FirebaseAuth/FirebaseAuthHelper registration removed)
lib/features/auth/auth_exports.dart   (export line removed)
```

## Safety

- **Refuses to run** (not just warns) if `IAuthRepository` is currently
  registered as `FirebaseAuthRepositoryImpl` in
  `signin_binding.dart` — deleting that class while it's still the
  active registration would break the build. Switch it back to
  `AuthRepositoryImpl(dataSource: Get.find())` first, then re-run this
  brick.
- Requires `--confirm` (or answering "yes" to the interactive prompt) —
  without it, nothing is deleted; it only prints what *would* be deleted.

## Usage

```sh
mason make remove_firebase --confirm
```
