# Secrets / Environment Variables

Secrets (API base URL, static app token, any future key) are never typed as
literals in source. They live in a gitignored `.env` file and get compiled
into an obfuscated `Env` class by `envied_generator`.

```
.env.example        # committed — the template of keys a fresh clone needs
.env                 # gitignored — your real local values, never committed
lib/core/constants/
├── env.dart         # @Envied class — committed, defines the field names
└── env.g.dart        # generated, gitignored (see below), obfuscated at build time
```

## First-time setup after cloning

```bash
cp .env.example .env        # macOS/Linux
Copy-Item .env.example .env # Windows PowerShell
# fill in real values in .env, then:
dart run build_runner build --delete-conflicting-outputs
```

## Adding a new secret

1. Add the key to `.env.example` (placeholder value) and to your own `.env` (real value).
2. Add a matching field to `lib/core/constants/env.dart`:
   ```dart
   @EnviedField(varName: 'NEW_KEY')
   static final String newKey = _Env.newKey;
   ```
3. Regenerate: `dart run build_runner build --delete-conflicting-outputs`.
4. Read it via `Env.newKey` — e.g. from `ApiEndPoints`, the way `baseUrl`/`appToken` already do.

## Why `env.g.dart` is the one generated file this template does *not* commit

Everything else generated — `.freezed.dart`, `.g.dart`, `lib/l10n/generated/`
— *is* committed, per this repo's usual convention. `env.g.dart` is the
exception: it embeds *your* `.env` values, obfuscated with a per-build XOR
key, not shared secrets every clone should reuse. Committing it would either
leak real secrets (if you filled in real values) or silently ship empty ones
(if you didn't) — neither is what the next developer who clones this wants
baked into their build.

## If `.env` is missing entirely

`build_runner` fails loudly and specifically:

```
E envied_generator:envied on lib/core/constants/env.dart:
  Environment variable not found for field `baseUrl`.
```

That is the expected/intended failure — it means you skipped the `cp
.env.example .env` step above, not that something is broken.

## If you just created `.env` and `build_runner` still fails the same way

The incremental build cache is stale from the earlier failed run — run
`dart run build_runner clean` once, then rebuild.

## CI/CD

Write `.env` from your CI secret store as a build step before `build_runner`,
e.g. `echo "$ENV_FILE_CONTENTS" > .env` in GitHub Actions — never commit a
real `.env` to get around this.

## Non-secret environment flags

For a build-time flag that isn't a secret (e.g. which named environment
you're targeting), `--dart-define` is still the right tool — it's visible in
plaintext in build logs/CI config, which is fine for a flavor name but not
for a token:

```bash
flutter run --dart-define=ENV=staging
```

Read in Dart: `const env = String.fromEnvironment('ENV', defaultValue: 'dev');`
