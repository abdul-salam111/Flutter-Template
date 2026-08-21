# Audit Prompt — Flutter Clean-Architecture Template

Use this prompt verbatim (or adapt lightly) to commission a fresh, independent
audit of this repository — e.g. after a batch of new features/bricks have
landed, or to get a second opinion from a different reviewer/model without
biasing them toward past findings.

---

## The prompt

> I have a Flutter Clean Architecture starter template that other developers
> use as the foundation for real production apps. I want you to review it as
> a senior Flutter/mobile architect would — not a style checker, but someone
> whose job is to catch what will actually hurt a team six months from now.
>
> **Project context** (so you don't have to rediscover it from scratch):
> - Stack: Flutter, Clean Architecture (`data/`/`domain/`/`presentation/` per
>   feature), **Provider** for state management, **GetIt** for DI,
>   **go_router** for routing, **Freezed** + **json_serializable** for models,
>   **Dio** for networking.
> - Code generation: **Mason** bricks live in `bricks/` —
>   `bootstrap_example_feature` (scaffolds the one hand-written reference
>   feature, `auth`, into a fresh/empty project), `create_feature` (generates
>   new features and wires them into routing/DI via marker-comment file
>   surgery), and `asset_generator` (regenerates `lib/core/constants/
>   app_images.dart` from `assets/`).
> - The one real feature is `lib/features/auth/` — `data/` and `domain/` are
>   shared across every auth sub-flow, `presentation/` is split one folder per
>   sub-flow (currently only `presentation/signin/`), each with its own
>   `views/` and `viewmodels/`.
> - CI (`.github/workflows/ci.yml`) is opt-in via GitHub repo variables
>   (`CI_ENABLED`, `BUILD_ENABLED`) — off by default so forks/clones aren't
>   forced into it. Android release signing is documented in `SIGNING.md`,
>   one keystore per downstream project (not shared).
> - `TEMPLATE_REVIEW.txt` (if present) is a **previous** audit of this exact
>   repo. **Do not read it, reference it, or let it bias this review** — do
>   your own independent pass from the current code as it stands today. If
>   useful, compare your own findings against it only *after* you've formed
>   your own opinions, to see what's already been fixed vs. what's new.
>
> **Scope**: `lib/`, `bricks/`, `mason.yaml`, `pubspec.yaml`,
> `analysis_options.yaml`, `test/`, `.github/workflows/`, `android/`
> (signing-relevant parts), `README.md`, `SIGNING.md` — everything read
> directly from the current working tree, not from memory or documentation
> claims.
>
> **What to evaluate**, roughly in this order of real-world impact:
> 1. **Does it actually work right now?** Clone it, run it, exercise the one
>    real screen/flow. Broken-in-the-box bugs (a button that's a no-op, an
>    invisible AppBar title from a color bug, a splash screen that never
>    navigates) are the highest-severity class — a template that doesn't work
>    out of the box loses all credibility before anyone reads the
>    architecture.
> 2. **Mason bricks, end to end.** Don't just read the `__brick__` templates —
>    actually run `mason make bootstrap_example_feature` and
>    `mason make create_feature` in a scratch copy of the repo, then run
>    `dart run build_runner build --delete-conflicting-outputs` against the
>    result, then `flutter analyze`. A brick that reads correctly but
>    generates code that doesn't compile, or that silently fails to wire a
>    new feature into DI/routing because a marker comment is missing, is a
>    landmine for every downstream developer. Verify the file-surgery hooks
>    (`post_gen.dart`) fail loudly with actionable errors when their
>    assumptions about existing file shape don't hold — not silently corrupt
>    files or no-op.
> 3. **DI** (`injection_container.dart`): are lifetimes correct (should this
>    really be a singleton vs. a factory)? Are `dispose:` callbacks wired for
>    anything that owns a `Timer`/`StreamSubscription`/native resource? Does
>    `sl.reset()` actually clean everything up (this matters for tests, not
>    just production)?
> 4. **Routing** (`go_router` setup): typo-safety of route names/paths, guard
>    behavior, what happens on an unresolvable route in production.
> 5. **State management**: Provider usage patterns, any shared mutable state
>    that should be scoped narrower, ViewModel lifecycle vs. widget lifecycle.
> 6. **Networking** (`DioHelper`, interceptors, `BaseRemoteDatasource`):
>    connectivity handling, retry/backoff behavior for transient failures,
>    error normalization consistency across the stack, whether anything here
>    could add real per-request latency or leak timers/subscriptions —
>    reproduce suspected issues with a real test (a scripted
>    `HttpClientAdapter`, not just reading the code and assuming).
> 7. **Testing & CI**: what's actually covered vs. what looks covered: run
>    `flutter test` yourself, don't trust that tests exist because files
>    exist. If CI is present, confirm it's wired to something real (does the
>    Android build job actually sign a real APK, or silently fall back to
>    debug signing without saying so?).
> 8. **Security/config**: hardcoded secrets or placeholder URLs, whether
>    environment/flavor strategy exists at all, whether anything writes
>    sensitive material (keystores, `.env`, `mason-lock.json`'s absolute
>    paths) into version control.
> 9. **Code quality**: dead/unused files that teach the wrong lesson by
>    existing (confirm "unused" via grep across the whole `lib/` tree, don't
>    assume), inconsistent typing (e.g. `int` where the platform API wants
>    `double`), off-by-one/logic bugs in utility functions (validators, date
>    math) — trace through a concrete input, don't eyeball it.
> 10. **Documentation & reproducibility**: does following the README from a
>     clean clone actually work? Are dependency versions/lockfiles consistent
>     between the root project and each brick's own `hooks/pubspec.yaml`?
>
> **Methodology requirements** — these are not optional:
> - **Verify, don't cite.** Don't report "this violates best practice X" as
>   the finding — show the concrete failure: the exact input, the exact
>   stack trace, the exact scenario where a real developer gets bitten. If
>   you claim something is broken, reproduce it (write a throwaway test, run
>   the brick, run the app) before writing it down. If you claim something
>   is fine, verify that too — don't assume.
> - **Severity is about blast radius and how hidden the bug is**, not about
>   how "clean" the code looks. A cosmetic inconsistency in an unused helper
>   is lower severity than a one-line color bug that makes production UI
>   invisible.
> - **Distinguish defects from opinions.** Put genuine architectural
>   tradeoffs (typed vs. string routes, whether `domain/entities` should
>   exist given the current pass-through data flow, import style) in their
>   own section, separate from actual bugs — argue your position, but don't
>   present a legitimate judgment call as an objective defect.
> - **Say what's good, too**, and be specific about *why* — a review that's
>   100% criticism is as useless as one that's 100% praise; call out
>   load-bearing infrastructure worth building on top of, not around.
> - **No unnecessary scope creep**: this is a review, not an implementation
>   pass — describe fixes precisely enough that someone could implement them
>   correctly, but don't write speculative code for hypothetical future
>   requirements the template doesn't have yet.
>
> **Output**: a single `.txt` file at the project root (not a temp/scratch
> location), organized as:
> - Part 1 — broken right now (if anything)
> - Part 2 — fragile / will bite eventually
> - Part 3 — genuine architectural tradeoffs (your opinion, labeled as such)
> - Part 4 — what's genuinely good, and why
> - A priority-ordered "if fixed incrementally, do it in this order" summary
>
> Each finding needs: where (file:line), why it matters (concrete scenario),
> severity, and a specific fix. Number findings so they can be referenced
> and addressed one at a time in follow-up conversations.

---

## Notes for whoever runs this

- Run it in a **fresh session** with no prior context from this repo's fix
  history, so the reviewer isn't anchored on what's already been resolved.
- If you want a second opinion rather than a fresh audit, tell the reviewer
  explicitly to read `TEMPLATE_REVIEW.txt` *after* forming independent
  findings, and to flag anywhere they disagree with a past "Status: fixed"
  or "Status: kept" entry — that's a genuinely useful signal, distinct from
  re-discovering the same list.
- Re-run the Mason-brick verification steps (methodology point 2) after any
  change to `bricks/`, `core/di/injection_container.dart`, or
  `core/routes/`, even outside a full audit — that's where regressions in
  this repo have actually happened before.
