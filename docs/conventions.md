# Conventions

Day-to-day rules. The structure itself is [architecture.md](architecture.md).

---

## Commands

| Command | When | What it protects |
|---|---|---|
| `flutter analyze` | always | `riverpod_lint` runs here as an **analyzer plugin**, not a dependency. One run covers the nested `example/counter` package too |
| `dart format .` | before committing | CI fails on a formatting difference |
| `flutter test` | always | includes the nine architecture assertions — no separate wiring |
| `cd example/counter && flutter test` | when the example changes | `flutter test` does not reach a nested package |
| `dart run build_runner build && git diff --exit-code` | after editing any annotated file | the only thing that catches a stale committed `*.g.dart` |

All five run in CI on every push and pull request (`.github/workflows/ci.yml`).

Two things that cost real time to learn:

- **`riverpod_lint` warnings cannot be suppressed.** Neither `// ignore:` nor
  `// ignore_for_file:` reaches them — they are `analysis_server_plugin` diagnostics, not
  core-analyzer lints. A false positive has to be fixed structurally.
- **`--delete-conflicting-outputs` was removed** from `build_runner` 2.17 and now prints
  `These options have been removed and were ignored`. Harmless, useless.

---

## Codegen is committed

`git ls-files | grep '\.g\.dart$'` lists the generated files, and `.gitignore` has no rule for
them. On purpose:

```
  ✓ THIS POLICY                       ✗ THE ALTERNATIVE
    git clone                           git clone
    flutter pub get                     flutter pub get
    flutter analyze  → clean            dart run build_runner build   ← an extra step,
    flutter test     → passing          flutter analyze                  and analyze FAILS
                                        flutter test                     before you run it
```

A template whose first step is a code-generation run is a worse template.

**The hazard this creates, and its single defence:**

```
   you edit an annotated source file
            │
            │  and forget to regenerate
            ▼
   the committed *.g.dart is now STALE
            │
            ├── flutter analyze ──▶ clean       ✗ analysis_options.yaml excludes **/*.g.dart,
            │                                      so generated files are invisible BY DESIGN
            ├── flutter test ─────▶ may pass    ✗
            │
            └── build_runner build && git diff --exit-code   ✓ THE ONLY GUARD
```

Run it before committing any change to an annotated file. A non-empty diff means the committed
output was stale: stage the regenerated files. CI runs it for both packages.

Note that `build.yaml` restricts the root build to `lib/**` and `test/**`. Without that, the root
`build_runner` claims `example/counter`'s sources and deletes its committed generated files.

---

## AsyncValue

| Rule | Why |
|---|---|
| `AsyncValue.valueOrNull` does not exist — use `.value` | removed in Riverpod 3.0 |
| `AsyncValue.copyWithPrevious` is `@internal` — do not call it | `invalid_use_of_internal_member: error` in `analysis_options.yaml` turns a violation into a build failure, which is the point |
| For a **nullable** value type, `hasValue` is the "loaded" test — not `value != null` | `.value` returns null both for *not loaded yet* and for *loaded as null*; `hasValue` tells them apart. An error state has no data record, so `hasValue` is false there too |
| Writes that must keep the displayed value go through a `Mutation` | a hand-set `AsyncLoading` discards the current value and flickers |

```
  ✗  state = const AsyncLoading();        ✓  saveShippingAddressMutation.run(ref, (tsx) async {
     state = await AsyncValue.guard(…);        await tsx.get(notifier).saveAddress(address);
                                             });
     the address disappears, the screen        the address stays on screen; pending and
     flickers, and the documented fix          error are observable as mutation state
     (copyWithPrevious) is @internal
```

`Mutation` lives in `package:hooks_riverpod/experimental/mutation.dart`. It is behind an
`experimental/` import path, and what that costs is
[decision 006](decisions/006-mutations-for-writes.md).

All four rules were re-verified against Riverpod 3.5.0 by reading its source.

---

## keepAlive

Hand-written providers default to `isAutoDispose = false`. **`@riverpod` codegen inverts this** —
every generated provider auto-disposes unless annotated `@Riverpod(keepAlive: true)`. So "automatic
memory release via autoDispose" is true only under codegen, and only for providers that have not
opted out.

Every `keepAlive` needs a one-line justification at the declaration. The current list:

| Provider | Justification |
|---|---|
| `sessionProvider` | identity must survive every navigation, or the app re-authenticates on each route change |
| `apiClientProvider` | the fake transport's store **is** the backing data; an autoDispose client would forget every write. A real client would discard its connection pool |

`riverpod_lint`'s `only_use_keep_alive_inside_keep_alive` catches the common mistake — a
`keepAlive` provider using an autoDispose one. It cannot be silenced, so the fix is structural:
either drop the `keepAlive` or promote what it uses.

---

## Testing

```
test/
├── architecture/dependency_rule_test.dart ···· the nine rules
├── features/order/order_submission_test.dart · the cross-feature operation
├── features/shipping/shipping_notifier_test.dart
├── pages/order/order_flow_test.dart ·········· the slice end to end, through the fake transport
├── pages/order/order_page_test.dart ·········· route-parameter scoping
├── pages/order/order_submission_test.dart ···· the enabled-state affordance
├── shared/routing/app_routes_test.dart
└── shared/session/session_test.dart
```

The tree mirrors **layers**, not features, because Flutter requires tests under a package-root
`test/`. Documented so it is not "fixed" later.

Substitution is `ProviderContainer(overrides: [...])`, or `ProviderScope(overrides: [...])` in
widget tests. `test/` is exempt from the barrel rule on purpose: overriding a repository is the
whole technique.

**Override `apiClientProvider` with `ApiClient(Duration.zero)` in widget tests.** The fake
transport has a real latency, and a pending `Future.delayed` outliving the widget tree fails the
test on a timer rather than on its own assertion. `ApiClient.empty()` drives the failure path —
every read 404s, and the assertion is that a domain failure comes out of `data/`.

Two timing patterns, both found by running the tests rather than by trusting a plan:

| Symptom | Cause and fix |
|---|---|
| a `StateError` wrapping the exception you expected | reading `someNotifierProvider.future` without an active `container.listen(...)` races the autoDispose scheduler. Keep a listener alive for the duration instead of widening the matcher |
| a flaky assertion across two features | one `await Future<void>.delayed(Duration.zero)` is not enough for **two** independent async notifiers — each is its own number of microtask hops. Await both futures explicitly |

`throwsA(anything)` appears twice in this suite, and both times it is a concession rather than a
goal: it will pass on a provider-lifecycle error as readily as on the domain error you meant. Where
the exception type is knowable, assert it — `throwsA(isA<OrderFailure>())`.

---

## Widgets and files

**One public widget per file.** Private `_Foo` helpers go in sibling files under the same folder.
Hard ceiling of 1000 lines; in practice a file past 200 is usually two files.

**Split a feature** when it owns more than one entity that can change independently, or when its
barrel would export more than ten symbols. Not machine-enforced.

**`StatefulWidget` is allowed.** `lib/app/app.dart` happens to use `HookWidget` because
`useMemoized` plus `useEffect` puts the creation and disposal of the router next to each other, but
a `StatefulWidget` would be equally correct. The thing to avoid is mixing UI lifecycle with
business state, not a particular base class.

**Dispose what you create.** A `GoRouter` owns listeners and a route-information provider;
`useEffect(() => router.dispose, [router])` is not optional.
